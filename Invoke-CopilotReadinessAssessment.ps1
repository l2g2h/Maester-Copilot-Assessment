#Requires -Version 7.4
<#
.SYNOPSIS
Runs the Microsoft 365 Copilot readiness pack and writes the results to an Output folder.

.DESCRIPTION
Checks that the PowerShell modules it needs are installed and installs any that are missing (unless
-SkipInstall), loads Maester, signs in (unless -SkipConnect), runs every test of this pack and writes the results
to a new time-stamped folder under Output in the folder you run the script from:

    <where you run it>\Output\<yyyyMMdd-HHmmss>\results.json
                                                 results.csv
                                                 summary.md

The results hold data from the tenant (user names, site addresses). Keep the Output folder out of
any repository; this repository's .gitignore already leaves it out.

Maester is found in this order: -MaesterPath; a Maester module already loaded in the session; a
folder named maester-secure-score or maester next to where you run the script or next to this
repository; the installed Maester module. Version 3.0 or later is needed.

.PARAMETER OutputPath
Folder that receives the run folders. Default: Output in the current folder.

.PARAMETER FastSiteList
Read the SharePoint site list without its detailed attributes. By default the list is read in detailed
mode, which is slower but fills in every value the site tests use (label, last content change, storage,
Restricted Content Discovery). Use this switch on a large tenant when the detailed read takes too
long, and treat those four tests' results with care: PnP PowerShell documents that some values then
show defaults that may not be correct.

.PARAMETER RequestOversharingReports
Before the tests run, asks SharePoint for the data access governance reports the oversharing tests
read (MP.COPILOT.4001 to 4007) and downloads the finished ones into the evidence folder, by running
Request-OversharingReports.ps1. Off by default, because a report that does not exist yet is requested,
which adds a report in the SharePoint admin center. Needs -SharePointAdminUrl, the SharePoint
Administrator role and Microsoft's SharePoint Online module (installed when missing). Not yet run
against a tenant.

.PARAMETER EvidencePath
Folder that holds the files exported from the Microsoft admin centers (the Copilot readiness and
usage reports, for example). Default: Evidence in the current folder. The tests that read an export
look only here; a file is recognized by its column headings, so its name does not matter. A test
whose export is missing gives Investigate with the steps to export it. The folder is never written
to. Like the results, the exports hold tenant data: keep them out of any repository.

.PARAMETER MaesterReport
Also write Maester's own report (HTML, Markdown and Maester's results file) for this run, into a folder
named maester inside the run's output folder. Off unless given. The checks still run once: this script's
own files are written from the same results. To do this the pack is installed from this copy into the
folder you run from, which leaves two small files there, maester-config.json and maester-packs.lock.json,
and a copy of the pack under .maester in your user profile. Nothing is sent to Maester (telemetry is off
for the install and the run).

.PARAMETER WordReport
Also writes three Word documents into the run's folder: "Copilot readiness - Executive summary.docx",
"Copilot readiness - Technical action list.docx" and "Copilot readiness - Implementation plan.docx". They
are built from this run's results.json by Export-CopilotReadinessWord.ps1; Microsoft Word is not needed to
write them. Off by default. Run that script by itself to make them again from an earlier run.

.PARAMETER BrandingFile
For -WordReport: a JSON file with PreparedBy, CoverImage, CoverImageWidthInches and AccentColor, the same
file the Secure Score documents use. Optional.

.PARAMETER PreparedBy
For -WordReport: who prepared the report, for the cover. Wins over the branding file.

.PARAMETER PreparedFor
For -WordReport: the organization the report is for, for the cover.

.PARAMETER MaesterPath
Path to Maester.psd1, or to a clone of Maester (its powershell\Maester.psd1 is used).

.PARAMETER Service
Services to sign in to. Graph is enough for the licensing and identity tests. Add ExchangeOnline and
SecurityCompliance for the mailbox, label, DLP, retention, audit and Insider Risk tests, and
SharePointOnline (with -SharePointClientId) for the SharePoint tests. Add Dataverse for the Copilot Studio
agent tests (MP.COPILOT.5003, 5010, 5015 to 5022); it signs in to Azure as well and needs the
Az.Accounts module, which is installed when missing. Tests whose service is not
connected are reported as Investigate, with the service to connect.

.PARAMETER SharePointClientId
Client ID of the app registration used for the SharePoint (PnP PowerShell) sign-in.

.PARAMETER SharePointAdminUrl
SharePoint admin URL, when it cannot be found automatically.

.PARAMETER TenantId
Tenant to sign in to. Optional.

.PARAMETER GraphClientId
Application (client) ID of your own app registration for the Microsoft Graph sign-in. Optional. Use it
when the account that runs the assessment is not an administrator and the tenant does not allow
Microsoft's shared sign-in app ("Need admin approval"). Give -TenantId with it.

.PARAMETER UseDeviceCode
Sign in to Microsoft Graph with a device code: the script prints a short code and a web address,
and you sign in in any browser. Use it when no sign-in window appears and the sign-in times out.

.PARAMETER SkipConnect
Do not sign in; use the connections the session already has.

.PARAMETER ExcludeManual
Leave out the manual checks (tag Manual).

.PARAMETER Quiet
Show only the numbered steps and the result table. Without it the script also shows the detailed
progress messages of Maester and of the sign-in, so a slow step can be seen to be working.

.PARAMETER SinglePass
Signs in to every service in this PowerShell window, as the script did before two passes existed. By default,
when SharePoint Online is asked for together with Exchange Online, Security & Compliance, Teams, Azure or
Dataverse, the script runs the SharePoint checks first in a PowerShell process of their own and combines the
results, because the SharePoint and Exchange sign-in modules cannot always be loaded in the same window.

.PARAMETER SkipInstall
Do not install missing PowerShell modules; stop and say which are missing instead. Without it the
script installs what the chosen services need from the PowerShell Gallery, for the current user:
Microsoft.Graph.Authentication (always), ExchangeOnlineManagement (ExchangeOnline or
SecurityCompliance) and PnP.PowerShell (SharePointOnline).

.EXAMPLE
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1

Signs in to Microsoft Graph and writes the results to .\Output\<time stamp>.

.EXAMPLE
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Quiet

The same run, showing only the five numbered steps and the result table.

.EXAMPLE
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Service Graph, ExchangeOnline, SecurityCompliance

Also runs the tests that need Exchange Online and Security & Compliance PowerShell.
#>
[CmdletBinding()]
param(
    [string] $OutputPath = (Join-Path (Get-Location) 'Output'),
    [string] $EvidencePath = (Join-Path (Get-Location) 'Evidence'),
    [switch] $RequestOversharingReports,
    [switch] $FastSiteList,
    [switch] $MaesterReport,
    [switch] $WordReport,
    [string] $BrandingFile,
    [string] $PreparedBy,
    [string] $PreparedFor,
    [string] $MaesterPath,
    [string[]] $Service = @('Graph'),
    [string] $SharePointClientId,
    [string] $SharePointAdminUrl,
    [string] $TenantId,
    [string] $GraphClientId,
    [switch] $UseDeviceCode,
    [switch] $SkipConnect,
    [switch] $ExcludeManual,
    [switch] $Quiet,
    [switch] $SkipInstall,
    [switch] $SinglePass,
    [Parameter(DontShow)] [switch] $SharePointPass,
    [Parameter(DontShow)] [switch] $TwoPassTest
)

$ErrorActionPreference = 'Stop'
$packPath = Join-Path $PSScriptRoot 'copilot-readiness'
$detail = -not $Quiet
$started = Get-Date
. (Join-Path $PSScriptRoot 'report/CopilotRunMerge.ps1')

# "-Service Graph,SharePointOnline" arrives as one text when the script is started with pwsh -File.
$allServices = @('Graph', 'Azure', 'ExchangeOnline', 'SecurityCompliance', 'Teams', 'SharePointOnline', 'Dataverse')
$Service = @($Service | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($Service -contains 'All') { $Service = $allServices }
$Service = @($Service | Select-Object -Unique)
$servicesAsked = $Service

# The run's output folder is made first, so every part of the run can write into it.
$runFolder = Join-Path $OutputPath (Get-Date -Format 'yyyyMMdd-HHmmss')
$runFolder = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($runFolder)
New-Item -ItemType Directory -Path $runFolder -Force | Out-Null

# Two passes: SharePoint Online in a process of its own. PnP.PowerShell and the Exchange Online module carry
# different copies of the same sign-in library; in one process, whichever loads second fails with "Method not
# found" (seen 2026-12-23 with PnP.PowerShell 3.5.0 and ExchangeOnlineManagement 3.11.1).
$clashing = @($Service | Where-Object { $_ -in 'ExchangeOnline', 'SecurityCompliance', 'Teams', 'Azure', 'Dataverse' })
$twoPass = ($Service -contains 'SharePointOnline') -and $clashing.Count -gt 0 -and -not $SinglePass -and -not $SharePointPass -and (-not $SkipConnect -or $TwoPassTest)
$sharePointPassFolder = Join-Path $runFolder 'sharepoint-pass'

function Write-Step {
    # One line per stage, with the time since the start, so a slow stage is visible.
    param([string] $Text)
    $elapsed = [int]((Get-Date) - $started).TotalSeconds
    Write-Host ("[{0,4}s] {1}" -f $elapsed, $Text) -ForegroundColor Cyan
}

# ---- Check the PowerShell modules the chosen services need ----
Write-Step 'Step 1 of 5: checking required PowerShell modules'
$needed = [ordered]@{ 'Microsoft.Graph.Authentication' = '2.27.0' }
if (@($Service | Where-Object { $_ -in 'ExchangeOnline', 'SecurityCompliance', 'All' }).Count -gt 0) { $needed['ExchangeOnlineManagement'] = '3.0.0' }
if (@($Service | Where-Object { $_ -in 'SharePointOnline', 'All' }).Count -gt 0) { $needed['PnP.PowerShell'] = '2.0.0' }
# Maester reaches Dataverse (the Copilot Studio agent checks) through an Azure sign-in, which needs Az.Accounts.
if (@($Service | Where-Object { $_ -in 'Dataverse', 'Azure', 'All' }).Count -gt 0) { $needed['Az.Accounts'] = '2.0.0' }
$missing = [System.Collections.Generic.List[string]]::new()
foreach ($name in $needed.Keys) {
    $have = Get-Module -Name $name -ListAvailable | Sort-Object Version -Descending | Select-Object -First 1
    if ($have -and $have.Version -ge [version]$needed[$name]) {
        Write-Host "         $name $($have.Version): installed"
        continue
    }
    $state = if ($have) { "version $($have.Version) is older than $($needed[$name])" } else { 'not installed' }
    if ($SkipInstall) {
        Write-Host "         ${name}: $state" -ForegroundColor Yellow
        $missing.Add($name)
        continue
    }
    Write-Host "         ${name}: $state. Installing for the current user from the PowerShell Gallery (this can take a few minutes)..." -ForegroundColor Yellow
    try {
        Install-Module -Name $name -MinimumVersion $needed[$name] -Scope CurrentUser -Force -AllowClobber -Verbose:$detail
        Write-Host "         ${name}: installed"
    }
    catch {
        Write-Host "         ${name}: could not be installed: $($_.Exception.Message)" -ForegroundColor Red
        $missing.Add($name)
    }
}
if ($missing.Count -gt 0 -and -not $TwoPassTest) {
    $commands = ($missing | ForEach-Object { "Install-Module $_ -Scope CurrentUser" }) -join '; '
    throw "Missing PowerShell modules: $($missing -join ', '). Install them and run again: $commands"
}

# ---- Pass 1 of 2: the SharePoint checks in their own PowerShell process ----
$sharePointPassOk = $false
if ($twoPass) {
    Write-Host ''
    Write-Host 'PASS 1 OF 2: SharePoint Online, in a PowerShell process of its own.' -ForegroundColor Cyan
    Write-Host '         SharePoint and Exchange cannot always sign in inside the same window, so the SharePoint checks run'
    Write-Host '         first and separately. You sign in to Microsoft Graph and SharePoint now, and again to Graph in pass 2.'
    $childArguments = [System.Collections.Generic.List[string]]::new()
    foreach ($value in '-NoProfile', '-File', $PSCommandPath, '-SharePointPass', '-Service', 'Graph,SharePointOnline', '-OutputPath', $sharePointPassFolder, '-EvidencePath', $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($EvidencePath)) { $childArguments.Add($value) }
    foreach ($name in 'MaesterPath', 'SharePointClientId', 'SharePointAdminUrl', 'TenantId', 'GraphClientId') {
        $value = Get-Variable -Name $name -ValueOnly
        if ($value) { $childArguments.Add("-$name"); $childArguments.Add("$value") }
    }
    foreach ($name in 'FastSiteList', 'MaesterReport', 'UseDeviceCode', 'SkipConnect', 'ExcludeManual', 'Quiet', 'SkipInstall', 'TwoPassTest') {
        if ((Get-Variable -Name $name -ValueOnly)) { $childArguments.Add("-$name") }
    }
    $powerShell = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
    try {
        & $powerShell @childArguments
        $sharePointPassOk = $LASTEXITCODE -eq 0
    }
    catch { Write-Host "         Pass 1 did not finish: $($_.Exception.Message)" -ForegroundColor Red }
    if (-not $sharePointPassOk) { Write-Host '         Pass 1 (SharePoint) did not finish. The SharePoint checks will show Investigate. Its output above says why.' -ForegroundColor Yellow }
    Write-Host ''
    Write-Host "PASS 2 OF 2: $(@($Service | Where-Object { $_ -ne 'SharePointOnline' }) -join ', ')." -ForegroundColor Cyan
    $Service = @($Service | Where-Object { $_ -ne 'SharePointOnline' })
}

# ---- Find and load Maester ----
Write-Step 'Step 2 of 5: loading Maester (loading from source files can take a minute or more on Windows)'
$manifest = $null
if ($MaesterPath) {
    $manifest = if (Test-Path -LiteralPath $MaesterPath -PathType Container) { Join-Path $MaesterPath 'powershell/Maester.psd1' } else { $MaesterPath }
    if (-not (Test-Path -LiteralPath $manifest)) { throw "Maester was not found at '$manifest'." }
}
elseif (-not (Get-Module -Name Maester)) {
    $roots = @((Get-Location).Path, (Split-Path -Parent $PSScriptRoot)) | Select-Object -Unique
    foreach ($root in $roots) {
        foreach ($name in 'maester-secure-score', 'maester') {
            $candidate = Join-Path $root "$name/powershell/Maester.psd1"
            if (-not $manifest -and (Test-Path -LiteralPath $candidate)) { $manifest = $candidate }
        }
    }
}
# Loading is never verbose: it prints one line for each of Maester's 1,500 or so functions and buries the run's own output.
if ($manifest) { Write-Host "         from $manifest"; Import-Module $manifest -Force -Verbose:$false }
elseif (-not (Get-Module -Name Maester)) { Import-Module Maester -Verbose:$false }

$maester = Get-Module -Name Maester | Select-Object -First 1
if (-not $maester) { throw 'Maester could not be loaded. Get a copy next to this repository (git clone https://github.com/maester365/maester) or pass -MaesterPath with the path to one.' }
if ($maester.Version -lt [version]'3.0') { throw "This pack needs Maester 3.0 or later; version $($maester.Version) was loaded from $($maester.ModuleBase). Pass -MaesterPath with the path to a newer copy." }
Write-Host "         Maester $($maester.Version) from $($maester.ModuleBase)"

# ---- Sign in ----
if (-not $SkipConnect) {
    # Each service signs in on its own and in a fixed order. In real runs (2026-12-08) one call for all services
    # failed: Az.Accounts and PnP.PowerShell carry their own copies of the sign-in library Microsoft Graph uses,
    # and whichever module loads first wins.
    $services = $Service
    $how = if ($UseDeviceCode) { 'a code and a web address are printed below; open the address in a browser and enter the code' } else { 'a sign-in window opens; look on the taskbar if you do not see it. If none appears and the sign-in times out, run again with -UseDeviceCode' }
    Write-Step "Step 3 of 5: signing in to $($services -join ', ') ($how)"
    Write-Host '         Each service opens its own sign-in. Use the same account every time.'
    Write-Host '         An account that is not an administrator may see "Need admin approval": close that page; see "Roles and consent" in the README.'

    # 1. Microsoft Graph first, alone. Loaded after Az.Accounts or PnP.PowerShell, its sign-in fails with
    #    "Method not found ... InteractiveBrowserCredential.AuthenticateAsync".
    if ($services -contains 'Graph') {
        $graphConnect = @{ Service = 'Graph'; IncludePreview = $true }
        if ($TenantId) { $graphConnect.TenantId = $TenantId }
        if ($GraphClientId) { $graphConnect.GraphClientId = $GraphClientId }
        if ($UseDeviceCode) { $graphConnect.UseDeviceCode = $true }
        try { Connect-Maester @graphConnect -Verbose:$detail -ErrorAction Continue } catch { Write-Warning "Microsoft Graph: $($_.Exception.Message)" }
        if (-not (Get-MgContext)) {
            throw 'The sign-in to Microsoft Graph did not complete, so the run cannot go on. If the message above says "Method not found", another module was loaded in this PowerShell window before Microsoft Graph: close the window, open a new PowerShell 7 window and run the script again. If no sign-in window appeared, add -UseDeviceCode.'
        }
    }

    # 2. SharePoint Online second, before the remaining services. Loaded after the Azure, Exchange Online or Teams
    #    modules, Connect-PnPOnline fails with "Method not found ... PnP.Framework.AuthenticationManager".
    if ($services -contains 'SharePointOnline') {
        if (-not $SharePointClientId) {
            Write-Warning 'SharePoint Online is left out: it needs -SharePointClientId (the PnP PowerShell app registration). Its tests will show Investigate.'
        }
        else {
            $sharePoint = @{ Service = 'SharePointOnline'; SharePointClientId = $SharePointClientId }
            if ($TenantId) { $sharePoint.TenantId = $TenantId }
            $adminUrl = $SharePointAdminUrl
            if (-not $adminUrl -and (Get-MgContext)) {
                # Without Graph in the same call Maester cannot work out the admin address, so it is worked out here.
                try {
                    $initial = @((Invoke-MgGraphRequest -Uri 'v1.0/domains?$select=id,isInitial' -OutputType PSObject).value | Where-Object { $_.isInitial }) | Select-Object -First 1
                    if ($initial) { $adminUrl = "https://$((([string]$initial.id) -split '\.')[0])-admin.sharepoint.com" }
                }
                catch { Write-Verbose "The SharePoint admin address could not be worked out: $($_.Exception.Message)" }
            }
            if ($adminUrl) {
                $sharePoint.SharePointAdminUrl = $adminUrl
                try { Connect-Maester @sharePoint -Verbose:$detail -ErrorAction Continue } catch { Write-Warning "SharePoint Online: $($_.Exception.Message) Its tests will show Investigate." }
            }
            else { Write-Warning 'The SharePoint admin address could not be worked out; pass -SharePointAdminUrl. SharePoint Online is left out.' }
        }
    }

    # 3. The rest in one call. One service that cannot connect must not stop the run.
    $others = @($services | Where-Object { $_ -notin 'Graph', 'SharePointOnline' })
    if ($others.Count -gt 0) {
        $connect = @{ Service = $others }
        if ($TenantId) { $connect.TenantId = $TenantId }
        try { Connect-Maester @connect -Verbose:$detail -ErrorAction Continue } catch { Write-Warning "Signing in did not finish for every service: $($_.Exception.Message) The run carries on with what is connected." }
    }

    # One assessment, one account: results read as different people are not one picture of the tenant.
    $accounts = [ordered]@{}
    $context = Get-MgContext
    if ($context -and $context.Account) { $accounts['Microsoft Graph'] = [string]$context.Account }
    $azAccount = try { [string](Get-AzContext -ErrorAction Stop).Account.Id } catch { '' }
    if ($azAccount) { $accounts['Azure'] = $azAccount }
    $exoAccount = try { [string](@(Get-ConnectionInformation -ErrorAction Stop | Where-Object { $_.State -eq 'Connected' })[0].UserPrincipalName) } catch { '' }
    if ($exoAccount) { $accounts['Exchange Online'] = $exoAccount }
    if (@($accounts.Values | ForEach-Object { $_.ToLowerInvariant() } | Select-Object -Unique).Count -gt 1) {
        Write-Warning "The services are signed in with different accounts ($(($accounts.GetEnumerator() | ForEach-Object { "$($_.Key): $($_.Value)" }) -join '; ')). The results then mix what each account may read. To use one account, close this window, open a new one and sign in with the same account each time."
    }
}
else { Write-Step 'Step 3 of 5: sign-in skipped (-SkipConnect); using the connections this session already has' }

# ---- Security & Compliance: clear Maester's stale session list, and retry through the browser ----
# Maester remembers the list of Exchange sessions for the whole session. A list taken before Security &
# Compliance connected keeps saying "not connected", so it is cleared before anything is checked.
$wantsCompliance = @($Service | Where-Object { $_ -in 'SecurityCompliance', 'All' }).Count -gt 0
if ($wantsCompliance -and (Get-Command -Name Clear-MtExoCache -ErrorAction SilentlyContinue)) {
    Clear-MtExoCache
    $complianceOk = $false
    try { $complianceOk = [bool](Test-MtConnection -Service SecurityCompliance -ErrorAction Stop) } catch { $complianceOk = $false }
    $ipps = Get-Command -Name Connect-IPPSSession -ErrorAction SilentlyContinue
    if (-not $complianceOk -and -not $SkipConnect -and -not $UseDeviceCode -and $ipps -and $ipps.Parameters.ContainsKey('DisableWAM')) {
        # The Windows sign-in window for Security & Compliance sometimes never opens ("Error Acquiring Token ...
        # Operation did not start in the allotted time"). The Exchange module can sign in through the browser instead.
        Write-Host '         Security & Compliance did not connect through the Windows sign-in window. Trying again through the browser (a browser tab opens)...' -ForegroundColor Yellow
        try {
            Connect-IPPSSession -DisableWAM -ShowBanner:$false -ErrorAction Stop -Verbose:$detail
            # The Security & Compliance session brings its own Get-AdminAuditLogConfig, which does not report the
            # tenant's audit setting. Put the Exchange Online one back, as Connect-Maester does after it connects.
            $sessions = @(Get-ConnectionInformation)
            $exchangeModules = @($sessions | Where-Object { $_.IsEopSession -ne $true -and $_.State -eq 'Connected' } | ForEach-Object { $_.ModuleName })
            if ($exchangeModules.Count -gt 0) {
                Remove-Item -Path 'Function:\Get-AdminAuditLogConfig' -Force -ErrorAction SilentlyContinue
                $exchangeModules | Import-Module -Function 'Get-AdminAuditLogConfig' | Out-Null
            }
        }
        catch { Write-Host "         The browser sign-in to Security & Compliance failed too: $($_.Exception.Message)" -ForegroundColor Red }
        Clear-MtExoCache
    }
}

# ---- Report which services are really connected ----
$connected = [ordered]@{}
foreach ($name in $Service) {
    if ($name -eq 'All') { continue }
    if ($name -eq 'Dataverse') {
        # Maester has no connection test for Dataverse; its own sign-in table above says whether it connected.
        Write-Host '         Dataverse: see the sign-in table above. If it did not connect, the agent checks (MP.COPILOT.5003, 5010, 5015 to 5022) show Investigate.'
        continue
    }
    $ok = $false
    try { $ok = [bool](Test-MtConnection -Service $name -ErrorAction Stop) } catch { $ok = $false }
    $connected[$name] = $ok
    if ($ok) { Write-Host "         ${name}: connected" }
    else { Write-Host "         ${name}: NOT connected. Its tests will show Investigate. Look at the sign-in table above for the reason." -ForegroundColor Yellow }
}
$notConnected = @($connected.Keys | Where-Object { -not $connected[$_] })

# ---- Run the pack ----
if ($RequestOversharingReports) {
    Write-Host ''
    Write-Host 'Oversharing reports: asking SharePoint for them and downloading the finished ones.' -ForegroundColor Cyan
    if (-not $SharePointAdminUrl) {
        Write-Warning '-RequestOversharingReports needs -SharePointAdminUrl (for example https://contoso-admin.sharepoint.com). Skipped; the oversharing tests will use whatever is already in the evidence folder.'
    }
    else {
        try {
            & (Join-Path $PSScriptRoot 'Request-OversharingReports.ps1') -SharePointAdminUrl $SharePointAdminUrl -EvidencePath $EvidencePath -SkipInstall:$SkipInstall -Quiet:$Quiet
        }
        catch {
            Write-Warning "The oversharing reports could not be requested: $($_.Exception.Message) The run continues with whatever is already in the evidence folder."
        }
    }
}

Write-Step "Step 4 of 5: running the pack in $packPath"

# The evidence folder reaches the pack as its setting CopilotReadiness.EvidencePath. Giving Maester a
# configuration makes it stop looking for config files, so a maester-config.json in the current folder
# is passed along first and the setting is laid over it.
$evidenceFolder = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($EvidencePath)
$evidenceFiles = @()
if (Test-Path -LiteralPath $evidenceFolder -PathType Container) {
    $evidenceFiles = @(Get-ChildItem -LiteralPath $evidenceFolder -Filter '*.csv' -File)
    Write-Host "  Evidence folder: $evidenceFolder ($($evidenceFiles.Count) .csv file(s))"
}
else {
    Write-Host "  Evidence folder: $evidenceFolder does not exist. The tests that read portal exports will give Investigate with the steps to export each file." -ForegroundColor Yellow
}
$runConfig = @()
$localConfig = Join-Path (Get-Location) 'maester-config.json'
if (Test-Path -LiteralPath $localConfig -PathType Leaf) { $runConfig += $localConfig }
$runConfig += @{ GlobalSettings = @{ 'CopilotReadiness.EvidencePath' = $evidenceFolder; 'CopilotReadiness.FastSiteList' = [bool]$FastSiteList } }


if ($MaesterReport) {
    # Maester's report is written by Invoke-Maester, which loads a pack only when it is installed. So the pack is
    # installed from this copy into the folder run from, then run once; the rows feed this script's files too.
    Write-Host '  -MaesterReport: installing the pack from this copy into the current folder, then running it through Invoke-Maester.'
    $telemetryBefore = $env:MAESTER_DISABLE_TELEMETRY
    $env:MAESTER_DISABLE_TELEMETRY = '1'
    try {
        Install-MtPack $packPath -Scope Project -Force -NonInteractive -AcceptRisk Low -InformationAction SilentlyContinue | Out-Null
        # Installing writes maester-config.json in the current folder; it goes first so the pack stays installed.
        $maesterConfig = @((Join-Path (Get-Location) 'maester-config.json')) + @($runConfig | Where-Object { $_ -isnot [string] })
        $maesterFolder = Join-Path $runFolder 'maester'
        $maesterResult = Invoke-Maester -Pack COPILOT -SkipBuiltIn -DisableTelemetry -SkipGraphConnect -NonInteractive -OutputFolder $maesterFolder -PassThru -Config $maesterConfig -Verbose:$detail
        $rows = @($maesterResult.Tests | Where-Object { "$($_.Id)" -like 'MP.COPILOT.*' })
        Write-Host "  Maester's own report: $maesterFolder"
    }
    finally { $env:MAESTER_DISABLE_TELEMETRY = $telemetryBefore }
}
else {
    $rows = @(Invoke-MtTest -Path $packPath -Config $runConfig -Verbose:$detail)
}
if ($ExcludeManual) { $rows = @($rows | Where-Object { @($_.Tag) -notcontains 'Manual' }) }
if ($rows.Count -eq 0) { throw 'The pack returned no results. Run Test-MtPack on the pack folder to see why.' }

# Each row also carries the remediation text and the links of the test's guide (Test.<ID>.md beside the test),
# so a report built from results.json can show what to do without opening the pack.
function Get-GuideSection {
    param([string] $Guide, [string] $Heading)
    $match = [regex]::Match($Guide, "(?ms)^#### $([regex]::Escape($Heading))\s*\r?\n(.*?)(?=^#### |^<!---|\z)")
    if ($match.Success) { $match.Groups[1].Value.Trim() } else { '' }
}
$guideFolder = Join-Path $packPath 'tests'

# Last line of defense: no result text leaves this script with a path under a user profile in it. The pack shortens
# its own paths; this also covers text that comes from Maester's own tests and from error messages.
function Hide-LocalPath {
    param([string] $Text)
    if ([string]::IsNullOrEmpty($Text)) { return $Text }
    $shorten = {
        param($match)
        $value = $match.Value.TrimEnd('\', '/', '.', ',', ';', ':', ')')
        $separator = if ($value -match '\\') { '\' } else { '/' }
        '...' + $separator + ($value -split '[\\/]')[-1] + $match.Value.Substring($value.Length)
    }
    $result = [regex]::Replace($Text, '(?i)\b[a-z]:\\Users\\[^\\\s`''"<>|*?]+(?:\\[^\\\s`''"<>|*?]+)*\\?', $shorten)
    [regex]::Replace($result, '(?<![\w.])/(?:home|Users)/[^/\s`''"<>|*?]+(?:/[^/\s`''"<>|*?]+)*/?', $shorten)
}

$flat = foreach ($row in ($rows | Sort-Object Id)) {
    $guidePath = Join-Path $guideFolder "Test.$($row.Id).md"
    $guide = if (Test-Path -LiteralPath $guidePath -PathType Leaf) { Get-Content -LiteralPath $guidePath -Raw } else { '' }
    [pscustomobject][ordered]@{
        Id           = $row.Id
        Title        = $row.Title
        Area         = $row.Area
        Severity     = $row.Severity
        Result       = "$($row.Result)"
        ReasonCode   = $row.ReasonCode
        ReasonDetail = Hide-LocalPath "$($row.ReasonDetail)".Trim()
        Detail       = Hide-LocalPath "$($row.ResultDetail.TestResult)".Trim()
        Tag          = (@($row.Tag) -join '; ')
        Recommendation = Get-GuideSection -Guide $guide -Heading 'Remediation action'
        Links          = Get-GuideSection -Guide $guide -Heading 'Related links'
    }
}

# ---- Combine with the SharePoint pass ----
$takenFromSharePointPass = @()
$maesterCombined = $false
if ($twoPass -and $sharePointPassOk) {
    $passResults = Get-ChildItem -LiteralPath $sharePointPassFolder -Filter 'results.json' -File -Recurse -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $passResults) {
        Write-Host '         Pass 1 (SharePoint) left no results file. The SharePoint checks show Investigate.' -ForegroundColor Yellow
    }
    else {
        $merged = Merge-CopilotReadinessRow -Main @($flat) -Other @(Get-Content -LiteralPath $passResults.FullName -Raw | ConvertFrom-Json)
        $flat = $merged.Row
        $takenFromSharePointPass = @($merged.TakenId)
        Write-Host "         Combined: $($takenFromSharePointPass.Count) check(s) taken from the SharePoint pass."
        if ($takenFromSharePointPass.Count -eq 0) { Write-Host '         No SharePoint check ran in pass 1. Look at its sign-in table above for the reason.' -ForegroundColor Yellow }

        # One combined report from Maester too: the rows of pass 1 go into this pass's results, then Maester writes its files again.
        if ($MaesterReport -and $maesterResult -and $takenFromSharePointPass.Count -gt 0) {
            try {
                $passMaester = Get-ChildItem -LiteralPath $passResults.DirectoryName -Filter 'TestResults-*.json' -File -Recurse | Where-Object { $_.Name -notmatch 'affected' } | Select-Object -First 1
                $passTests = @{}
                foreach ($test in @((Get-Content -LiteralPath $passMaester.FullName -Raw | ConvertFrom-Json).Tests)) { $passTests["$($test.Id)"] = $test }
                $position = 0
                $maesterResult.Tests = @(foreach ($test in $maesterResult.Tests) {
                    $position++
                    $chosen = if ("$($test.Id)" -in $takenFromSharePointPass -and $passTests.ContainsKey("$($test.Id)")) { $passTests["$($test.Id)"] } else { $test }
                    if ($chosen.PSObject.Properties['Index']) { $chosen.Index = $position }
                    $chosen
                })
                foreach ($word in 'Passed', 'Failed', 'Investigate', 'Skipped', 'Error', 'NotRun') {
                    if ($maesterResult.PSObject.Properties["${word}Count"]) { $maesterResult."${word}Count" = @($maesterResult.Tests | Where-Object { "$($_.Result)" -eq $word }).Count }
                }
                if ($maesterResult.PSObject.Properties['Result']) { $maesterResult.Result = if (@($maesterResult.Tests | Where-Object { "$($_.Result)" -in 'Failed', 'Error' }).Count -gt 0) { 'Failed' } else { 'Passed' } }
                $maesterCombined = $true
            }
            catch { Write-Host "         Maester's own report could not be combined and shows pass 2 only: $($_.Exception.Message)" -ForegroundColor Yellow }
        }
    }
}

# ---- Maester's own files: no PC name, no user name, no folder under a user profile ----
# Maester records the computer, the Windows user and full paths in its results (and packs them into the HTML
# page). A report that goes to a client must not carry them, so they are removed and the files written again.
function Hide-ResultLocalDetail {
    param($Node, [int] $Depth = 0)
    if ($null -eq $Node -or $Depth -gt 6 -or $Node -is [string] -or $Node -is [valuetype] -or $Node -is [scriptblock]) { return }
    if ($Node -is [System.Collections.IDictionary]) {
        foreach ($key in @($Node.Keys)) {
            if ($Node[$key] -is [string]) { $Node[$key] = Hide-LocalPath $Node[$key] } else { Hide-ResultLocalDetail -Node $Node[$key] -Depth ($Depth + 1) }
        }
        return
    }
    if ($Node -is [System.Collections.IEnumerable]) {
        foreach ($entry in $Node) { Hide-ResultLocalDetail -Node $entry -Depth ($Depth + 1) }
        return
    }
    if ($Node -isnot [System.Management.Automation.PSCustomObject] -and "$($Node.GetType().FullName)" -notmatch '^Maester') { return }
    foreach ($property in $Node.PSObject.Properties) {
        if (-not $property.IsSettable) { continue }
        $value = $property.Value
        if ($value -is [string]) {
            $clean = Hide-LocalPath $value
            if ($clean -ne $value) { $property.Value = $clean }
        }
        else { Hide-ResultLocalDetail -Node $value -Depth ($Depth + 1) }
    }
}
if ($MaesterReport -and $maesterResult) {
    try {
        Hide-ResultLocalDetail -Node $maesterResult
        $systemInfo = if ($maesterResult.PSObject.Properties['SystemInfo']) { $maesterResult.SystemInfo } else { $null }
        foreach ($name in 'UserName', 'MachineName', 'UserDomain') {
            if ($null -eq $systemInfo) { break }
            if ($systemInfo -is [System.Collections.IDictionary]) { if ($systemInfo.Contains($name)) { $systemInfo[$name] = '' } }
            elseif ($systemInfo.PSObject.Properties[$name]) { $systemInfo.$name = '' }
        }
        $htmlFile = Get-ChildItem -LiteralPath $maesterFolder -Filter 'TestResults-*.html' -File | Select-Object -First 1
        $jsonFile = Get-ChildItem -LiteralPath $maesterFolder -Filter 'TestResults-*.json' -File | Where-Object { $_.Name -notmatch 'affected' } | Select-Object -First 1
        $markdownFile = Get-ChildItem -LiteralPath $maesterFolder -Filter 'TestResults-*.md' -File | Where-Object { $_.Name -notmatch 'summary' } | Select-Object -First 1
        if ($htmlFile) { Get-MtHtmlReport -MaesterResults $maesterResult | Out-File -LiteralPath $htmlFile.FullName -Encoding UTF8 }
        if ($jsonFile) { $maesterResult | ConvertTo-Json -Depth 5 -WarningAction SilentlyContinue | Out-File -LiteralPath $jsonFile.FullName -Encoding UTF8 }
        if ($markdownFile) {
            # Maester does not export its Markdown writer, so it is called inside the module. When that fails the file
            # it already wrote is kept and only cleaned.
            $markdown = ''
            try { $markdown = (& $maester { param($results) Get-MtMarkdownReport -MaesterResults $results } $maesterResult | Out-String).TrimEnd() } catch { $markdown = '' }
            if (-not $markdown) { $markdown = (Get-Content -LiteralPath $markdownFile.FullName -Raw) }
            Hide-LocalPath $markdown | Out-File -LiteralPath $markdownFile.FullName -Encoding UTF8
        }
        if ($maesterCombined) {
            # Maester's short summary file counts pass 2 only and cannot be written again from here; summary.md in the run folder has the combined counts.
            Get-ChildItem -LiteralPath $maesterFolder -Filter 'TestResults-*-summary.md' -File | Remove-Item -Force -ErrorAction SilentlyContinue
            Write-Host "         Maester's own report now holds both passes: $maesterFolder"
        }
    }
    catch { Write-Host "         Maester's own report could not be written again: $($_.Exception.Message) It may show one pass only and may name this PC and user; do not hand it on as it is." -ForegroundColor Yellow }
}

# ---- Write the results ----
Write-Step 'Step 5 of 5: writing the results'
$flat | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $runFolder 'results.json') -Encoding utf8
$flat | Export-Csv -LiteralPath (Join-Path $runFolder 'results.csv') -Encoding utf8

$counts = $flat | Group-Object Result | Sort-Object Name
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('# Microsoft 365 Copilot readiness: run summary')
$lines.Add('')
$lines.Add("Run: $(Get-Date -Format 'yyyy-MM-dd HH:mm'). Maester $($maester.Version). Services asked for: $($servicesAsked -join ', ').$(if ($twoPass) { ' SharePoint Online ran as a separate pass.' })")
$lines.Add('')
$lines.Add("Evidence folder: $($evidenceFiles.Count) .csv file(s) found.")
if ($notConnected.Count -gt 0) {
    $lines.Add('')
    $lines.Add("**Not connected: $($notConnected -join ', ').** The tests that need these services could not run and show Investigate; this run is incomplete for them.")
}
$lines.Add('')
$lines.Add((($counts | ForEach-Object { "$($_.Name): $($_.Count)" }) -join ' | '))
foreach ($area in ($flat | Group-Object Area | Sort-Object { ($_.Group | Select-Object -First 1).Id })) {
    $lines.Add('')
    $lines.Add("## $($area.Name)")
    $lines.Add('')
    $lines.Add('| ID | Result | Check |')
    $lines.Add('| --- | --- | --- |')
    foreach ($item in $area.Group) { $lines.Add("| $($item.Id) | $($item.Result) | $($item.Title) |") }
}
$lines | Set-Content -LiteralPath (Join-Path $runFolder 'summary.md') -Encoding utf8

# ---- The Word documents, when asked for ----
if ($WordReport -and -not $SharePointPass) {
    Write-Host '         Writing the Word documents'
    # Maester's own tests, so the implementation plan can print the steps of a test a check points to.
    $maesterTests = @((Join-Path $maester.ModuleBase 'builtin-pester'), (Join-Path $maester.ModuleBase '../tests')) | Where-Object { Test-Path -LiteralPath $_ -PathType Container } | Select-Object -First 1
    $word = @{ ResultsPath = (Join-Path $runFolder 'results.json'); OutputFolder = $runFolder; Quiet = [bool]$Quiet }
    if ($maesterTests) { $word.MaesterTestsPath = "$maesterTests" }
    if ($BrandingFile) { $word.BrandingFile = $BrandingFile }
    if ($PreparedBy) { $word.PreparedBy = $PreparedBy }
    if ($PreparedFor) { $word.PreparedFor = $PreparedFor }
    try { & (Join-Path $PSScriptRoot 'Export-CopilotReadinessWord.ps1') @word }
    catch { Write-Host "         The Word documents could not be written: $($_.Exception.Message)" -ForegroundColor Red }
}

$flat | Format-Table Id, Result, Title -AutoSize | Out-Host
Write-Host (($counts | ForEach-Object { "$($_.Name): $($_.Count)" }) -join ' | ')
if ($notConnected.Count -gt 0) { Write-Host "Not connected: $($notConnected -join ', '). The tests that need these services were skipped." -ForegroundColor Yellow }
Write-Step "Done. Results written to $runFolder"
