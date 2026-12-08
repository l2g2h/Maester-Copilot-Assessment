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
look only here; a file is recognised by its column headings, so its name does not matter. A test
whose export is missing gives Investigate with the steps to export it. The folder is never written
to. Like the results, the exports hold tenant data: keep them out of any repository.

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
    [string] $MaesterPath,
    [string[]] $Service = @('Graph'),
    [string] $SharePointClientId,
    [string] $SharePointAdminUrl,
    [string] $TenantId,
    [switch] $UseDeviceCode,
    [switch] $SkipConnect,
    [switch] $ExcludeManual,
    [switch] $Quiet,
    [switch] $SkipInstall
)

$ErrorActionPreference = 'Stop'
$packPath = Join-Path $PSScriptRoot 'copilot-readiness'
$detail = -not $Quiet
$started = Get-Date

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
if ($missing.Count -gt 0) {
    $commands = ($missing | ForEach-Object { "Install-Module $_ -Scope CurrentUser" }) -join '; '
    throw "Missing PowerShell modules: $($missing -join ', '). Install them and run again: $commands"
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
if ($manifest) { Write-Host "         from $manifest"; Import-Module $manifest -Force -Verbose:$detail }
elseif (-not (Get-Module -Name Maester)) { Import-Module Maester -Verbose:$detail }

$maester = Get-Module -Name Maester | Select-Object -First 1
if (-not $maester) { throw 'Maester could not be loaded. Get a copy next to this repository (git clone https://github.com/maester365/maester) or pass -MaesterPath with the path to one.' }
if ($maester.Version -lt [version]'3.0') { throw "This pack needs Maester 3.0 or later; version $($maester.Version) was loaded from $($maester.ModuleBase). Pass -MaesterPath with the path to a newer copy." }
Write-Host "         Maester $($maester.Version) from $($maester.ModuleBase)"

# ---- Sign in ----
if (-not $SkipConnect) {
    $connect = @{ Service = $Service; IncludePreview = $true }
    if ($TenantId) { $connect.TenantId = $TenantId }
    if ($SharePointClientId) { $connect.SharePointClientId = $SharePointClientId }
    if ($SharePointAdminUrl) { $connect.SharePointAdminUrl = $SharePointAdminUrl }
    if ($UseDeviceCode) { $connect.UseDeviceCode = $true }
    $how = if ($UseDeviceCode) { 'a code and a web address are printed below; open the address in a browser and enter the code' } else { 'a sign-in window opens; look on the taskbar if you do not see it. If none appears and the sign-in times out, run again with -UseDeviceCode' }
    Write-Step "Step 3 of 5: signing in to $($Service -join ', ') ($how)"
    Connect-Maester @connect -Verbose:$detail
    if ($Service -contains 'Graph' -and -not (Get-MgContext)) { throw 'The sign-in to Microsoft Graph did not complete, so every test would be skipped. Run again; add -UseDeviceCode if no sign-in window appeared.' }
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

$rows = @(Invoke-MtTest -Path $packPath -Config $runConfig -Verbose:$detail)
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
        ReasonDetail = "$($row.ReasonDetail)".Trim()
        Detail       = "$($row.ResultDetail.TestResult)".Trim()
        Tag          = (@($row.Tag) -join '; ')
        Recommendation = Get-GuideSection -Guide $guide -Heading 'Remediation action'
        Links          = Get-GuideSection -Guide $guide -Heading 'Related links'
    }
}

# ---- Write the results ----
Write-Step 'Step 5 of 5: writing the results'
$runFolder = Join-Path $OutputPath (Get-Date -Format 'yyyyMMdd-HHmmss')
New-Item -ItemType Directory -Path $runFolder -Force | Out-Null

$flat | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $runFolder 'results.json') -Encoding utf8
$flat | Export-Csv -LiteralPath (Join-Path $runFolder 'results.csv') -Encoding utf8

$counts = $flat | Group-Object Result | Sort-Object Name
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('# Microsoft 365 Copilot readiness: run summary')
$lines.Add('')
$lines.Add("Run: $(Get-Date -Format 'yyyy-MM-dd HH:mm'). Maester $($maester.Version). Services asked for: $($Service -join ', ').")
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

$flat | Format-Table Id, Result, Title -AutoSize | Out-Host
Write-Host (($counts | ForEach-Object { "$($_.Name): $($_.Count)" }) -join ' | ')
if ($notConnected.Count -gt 0) { Write-Host "Not connected: $($notConnected -join ', '). The tests that need these services were skipped." -ForegroundColor Yellow }
Write-Step "Done. Results written to $runFolder"
