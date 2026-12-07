<#
.SYNOPSIS
Asks SharePoint for the data access governance reports the Copilot readiness pack reads, and downloads the ones that are ready into the evidence folder.

.DESCRIPTION
NOT YET RUN AGAINST A TENANT. Every command below is taken from Microsoft's documentation
(https://learn.microsoft.com/sharepoint/powershell-for-data-access-governance), but this script has
only been checked for syntax. Read the output of a first run with that in mind.

The pack's oversharing tests (MP.COPILOT.4001 to 4007) read four reports as .csv files from the
evidence folder. You can download them by hand from the SharePoint admin center. This script does the
same through Microsoft's SharePoint Online module:

  1. Site permissions across your organization, SharePoint sites
  2. Site permissions across your organization, OneDrive accounts
  3. Content shared with "Everyone except external users"
  4. Content shared with "Everyone"

For each report it looks at what SharePoint already has:
  - a finished report: the newest one is downloaded into the evidence folder and its age is shown.
    When it is older than -MaximumReportAgeDays (30 by default) and no newer one is on its way,
    SharePoint is also asked for a new one;
  - a report still being generated and none finished: nothing is done, run the script again later;
  - no report at all: SharePoint is asked to generate one.
Asking for a report IS A CHANGE IN THE TENANT: a report appears under Reports > Data access
governance in the SharePoint admin center. Nothing else is changed.

The script never waits. Microsoft states that the first site permissions report takes up to five days
and later ones up to 24 hours, and that a site permissions report can be generated again only once
every 30 days; that is where the default of 30 comes from. If SharePoint refuses a new report, the
script says so and carries on with the one it downloaded.

While a report is being generated there is no command that gives the same tenant-wide permission
counts at once; computing them is what the report does. What you can read straight away:
  - the newest finished report, even an old one (this script downloads it);
  - the pack's live SharePoint tests, with SharePoint Online among the services: tenant sharing
    settings (MP.COPILOT.4008, 4009) and per-site facts (4010, 4013, 4018, 4020);
  - Microsoft's recent-activity reports (links and "Everyone except external users" grants of the
    last 28 days), described in the article linked below. The pack's tests do not read those.

What you need:
  - the SharePoint Administrator role; reports 3 and 4 also need the SharePoint Advanced Management
    Administrator role;
  - SharePoint Advanced Management, or a Microsoft 365 Copilot licence in the tenant;
  - the module Microsoft.Online.SharePoint.PowerShell, version 16.0.25409 or later (16.0.27215.12000 or
    later for reports 3 and 4). It is installed for the current user when missing.

The module is written for Windows PowerShell. In PowerShell 7 on Windows this script loads it through
PowerShell's Windows PowerShell compatibility (Import-Module -UseWindowsPowerShell). If that does not
work on your PC, run this script in Windows PowerShell 5.1 instead; it needs nothing from Maester.

.PARAMETER SharePointAdminUrl
Address of the SharePoint admin center, for example https://contoso-admin.sharepoint.com

.PARAMETER EvidencePath
Folder the finished reports are downloaded into. Default: Evidence in the current folder. Created when missing.

.PARAMETER MaximumReportAgeDays
A finished report older than this many days is still downloaded, and a new one is requested as well.
Default 30, the interval at which Microsoft allows a new site permissions report. 0 requests a new
report on every run; a large number such as 100000 never requests one while a finished report exists.

.PARAMETER SkipInstall
Do not install the SharePoint Online module when it is missing; stop instead.

.PARAMETER Quiet
Show only the numbered steps and the summary.

.EXAMPLE
.\Maester-Copilot-Assessment\Request-OversharingReports.ps1 -SharePointAdminUrl https://contoso-admin.sharepoint.com

Requests the reports that do not exist yet and downloads the finished ones into .\Evidence.

.LINK
https://learn.microsoft.com/sharepoint/powershell-for-data-access-governance
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $SharePointAdminUrl,

    [string] $EvidencePath = (Join-Path (Get-Location) 'Evidence'),

    [ValidateRange(0, 100000)]
    [int] $MaximumReportAgeDays = 30,

    [switch] $SkipInstall,

    [switch] $Quiet
)

$ErrorActionPreference = 'Stop'
$detail = -not $Quiet
$started = Get-Date
$moduleName = 'Microsoft.Online.SharePoint.PowerShell'
$minimumVersion = [version]'16.0.25409'
$sharedItemsVersion = [version]'16.0.27215.12000'

function Write-Step {
    param([string] $Text)
    Write-Host ''
    Write-Host ("[{0,5:N0}s] {1}" -f ((Get-Date) - $started).TotalSeconds, $Text) -ForegroundColor Cyan
}

# The four reports. Entity, type, workload and the extra arguments are the ones in Microsoft's article.
$reports = @(
    [pscustomobject]@{ Title = 'Site permissions, SharePoint sites'; Entity = 'PermissionedUsers'; Workload = 'SharePoint'; Extra = @{ CountOfUsersMoreThan = 0; Name = 'CopilotReadinessSharePoint' }; NeedsVersion = $minimumVersion }
    [pscustomobject]@{ Title = 'Site permissions, OneDrive accounts'; Entity = 'PermissionedUsers'; Workload = 'OneDriveForBusiness'; Extra = @{ CountOfUsersMoreThan = 0; Name = 'CopilotReadinessOneDrive' }; NeedsVersion = $minimumVersion }
    [pscustomobject]@{ Title = 'Content shared with "Everyone except external users"'; Entity = 'EveryoneExceptExternalUsers'; Workload = $null; Extra = @{}; NeedsVersion = $sharedItemsVersion }
    [pscustomobject]@{ Title = 'Content shared with "Everyone"'; Entity = 'Everyone'; Workload = $null; Extra = @{}; NeedsVersion = $sharedItemsVersion }
)

Write-Step 'Step 1 of 4: checking the SharePoint Online module'
$installed = Get-Module -ListAvailable -Name $moduleName | Sort-Object Version -Descending | Select-Object -First 1
if ($PSVersionTable.PSEdition -eq 'Core' -and -not $installed) {
    # In PowerShell 7 the module may be installed only for Windows PowerShell; ask that side.
    try {
        $found = & powershell.exe -NoProfile -Command "(Get-Module -ListAvailable -Name $moduleName | Sort-Object Version -Descending | Select-Object -First 1).Version.ToString()" 2>$null
        if ($found) { $installed = [pscustomobject]@{ Version = [version]$found } }
    }
    catch { Write-Verbose "Windows PowerShell could not be asked for the module: $($_.Exception.Message)" }
}
if (-not $installed -or $installed.Version -lt $minimumVersion) {
    if ($SkipInstall) { throw "$moduleName $minimumVersion or later is needed and -SkipInstall was given. Install it with: Install-Module $moduleName -Scope CurrentUser" }
    Write-Host "  $moduleName $minimumVersion or later was not found. Installing it for the current user..."
    if ($PSVersionTable.PSEdition -eq 'Core') {
        # Installed on the Windows PowerShell side, because that is where the module runs.
        & powershell.exe -NoProfile -Command "Install-Module $moduleName -Scope CurrentUser -Force -AllowClobber"
        $found = & powershell.exe -NoProfile -Command "(Get-Module -ListAvailable -Name $moduleName | Sort-Object Version -Descending | Select-Object -First 1).Version.ToString()"
        $installed = [pscustomobject]@{ Version = [version]$found }
    }
    else {
        Install-Module $moduleName -Scope CurrentUser -Force -AllowClobber -Verbose:$detail
        $installed = Get-Module -ListAvailable -Name $moduleName | Sort-Object Version -Descending | Select-Object -First 1
    }
}
Write-Host "  $moduleName $($installed.Version) is installed."
if ($PSVersionTable.PSEdition -eq 'Core') {
    if (-not $IsWindows) { throw "$moduleName runs on Windows only." }
    Write-Host '  PowerShell 7: loading the module through Windows PowerShell compatibility.'
    Import-Module $moduleName -UseWindowsPowerShell -WarningAction SilentlyContinue
}
else {
    Import-Module $moduleName -DisableNameChecking
}
foreach ($command in 'Connect-SPOService', 'Get-SPODataAccessGovernanceInsight', 'Start-SPODataAccessGovernanceInsight', 'Export-SPODataAccessGovernanceInsight') {
    if (-not (Get-Command $command -ErrorAction SilentlyContinue)) { throw "The command $command is not available after loading $moduleName. Run this script in Windows PowerShell 5.1, or update the module." }
}

Write-Step "Step 2 of 4: signing in to $SharePointAdminUrl (a sign-in window may open)"
Connect-SPOService -Url $SharePointAdminUrl

Write-Step 'Step 3 of 4: looking at the reports SharePoint has'
if (-not (Test-Path -LiteralPath $EvidencePath -PathType Container)) {
    New-Item -ItemType Directory -Path $EvidencePath -Force | Out-Null
    Write-Host "  Created the evidence folder $EvidencePath"
}
$evidenceFolder = (Resolve-Path -LiteralPath $EvidencePath).ProviderPath
$summary = foreach ($report in $reports) {
    $outcome = [pscustomobject]@{ Report = $report.Title; Action = ''; Detail = '' }
    try {
        if ($installed.Version -lt $report.NeedsVersion) {
            $outcome.Action = 'Not done'
            $outcome.Detail = "Needs $moduleName $($report.NeedsVersion) or later; $($installed.Version) is installed. Run: Update-Module $moduleName"
            $outcome
            continue
        }
        $existing = @(Get-SPODataAccessGovernanceInsight -ReportEntity $report.Entity | Where-Object { $_.ReportType -eq 'Snapshot' })
        if ($report.Workload) { $existing = @($existing | Where-Object { $_.Workload -eq $report.Workload }) }
        # A site permissions report made with a higher user-count threshold leaves sites out, so only threshold 0 is used.
        if ($report.Entity -eq 'PermissionedUsers') { $existing = @($existing | Where-Object { [int]$_.CountOfUsersMoreThan -eq 0 }) }

        $finished = $existing | Where-Object { $_.Status -eq 'Completed' } | Sort-Object { [datetime]$_.CreatedDateTime } -Descending | Select-Object -First 1
        $pending = @($existing | Where-Object { $_.Status -ne 'Completed' })
        $arguments = @{ ReportEntity = $report.Entity; ReportType = 'Snapshot' }
        if ($report.Workload) { $arguments.Workload = $report.Workload }
        foreach ($key in $report.Extra.Keys) { $arguments[$key] = $report.Extra[$key] }

        if ($finished) {
            Export-SPODataAccessGovernanceInsight -ReportID $finished.ReportId -DownloadPath $evidenceFolder
            $age = [int][math]::Floor(((Get-Date) - [datetime]$finished.CreatedDateTime).TotalDays)
            $outcome.Action = 'Downloaded'
            $outcome.Detail = "Report of $($finished.CreatedDateTime), $age day(s) old, saved in the evidence folder."
            if ($age -ge $MaximumReportAgeDays) {
                if ($pending.Count -gt 0) {
                    $outcome.Detail += " A newer one is already being generated (status: $(($pending | ForEach-Object { $_.Status } | Select-Object -Unique) -join ', '))."
                }
                else {
                    try {
                        $requested = Start-SPODataAccessGovernanceInsight @arguments
                        $outcome.Action = 'Downloaded; new one requested'
                        $outcome.Detail += " It is older than $MaximumReportAgeDays days, so SharePoint was asked for a new one (status $($requested.Status)). Run this script again later to download it."
                    }
                    catch {
                        $outcome.Detail += " It is older than $MaximumReportAgeDays days, but SharePoint did not accept a request for a new one: $($_.Exception.Message)"
                    }
                }
            }
        }
        elseif ($pending.Count -gt 0) {
            $outcome.Action = 'Still being generated'
            $outcome.Detail = "Status: $(($pending | ForEach-Object { $_.Status } | Select-Object -Unique) -join ', '). Run this script again later."
        }
        else {
            $requested = Start-SPODataAccessGovernanceInsight @arguments
            $outcome.Action = 'Requested'
            $outcome.Detail = "SharePoint was asked to generate it (status $($requested.Status)). Run this script again later to download it."
        }
    }
    catch {
        $outcome.Action = 'Failed'
        $outcome.Detail = $_.Exception.Message
    }
    Write-Host ("  {0}: {1}. {2}" -f $outcome.Report, $outcome.Action, $outcome.Detail)
    $outcome
}

# Microsoft's portal delivers some of these reports as a ZIP file holding the .csv. The tests read .csv files only,
# so any archive downloaded during this run is unpacked beside itself.
foreach ($archive in @(Get-ChildItem -LiteralPath $evidenceFolder -Filter '*.zip' -File | Where-Object { $_.LastWriteTime -ge $started })) {
    try {
        Expand-Archive -LiteralPath $archive.FullName -DestinationPath $evidenceFolder -Force
        Write-Host "  Unpacked $($archive.Name) in the evidence folder."
    }
    catch { Write-Warning "Could not unpack $($archive.Name): $($_.Exception.Message) Unpack it by hand; the tests read .csv files only." }
}

Write-Step 'Step 4 of 4: summary'
$summary | Format-Table Report, Action -AutoSize | Out-String | Write-Host
Write-Host "Evidence folder: $evidenceFolder"
if ($summary | Where-Object { $_.Action -in 'Requested', 'Still being generated', 'Downloaded; new one requested' }) {
    Write-Host 'Some reports are being generated. Microsoft: the first site permissions report takes up to five days, later ones up to 24 hours.' -ForegroundColor Yellow
    Write-Host 'Meanwhile: a downloaded report, even an old one, is read by the tests; and a run with SharePoint Online among the services gives the tenant sharing settings and per-site facts at once. No command gives the tenant-wide permission counts before the report is ready.' -ForegroundColor Yellow
}
if ($summary | Where-Object { $_.Action -in 'Failed', 'Not done' }) {
    Write-Host 'Some reports could not be handled; see the lines above. You can also download them by hand: SharePoint admin center > Reports > Data access governance.' -ForegroundColor Yellow
}
