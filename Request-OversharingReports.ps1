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
  - a finished report: it is downloaded into the evidence folder;
  - a report still being generated: nothing is done, run the script again later;
  - no report at all: SharePoint is asked to generate one. THIS IS A CHANGE IN THE TENANT: a report
    appears under Reports > Data access governance in the SharePoint admin center.

The script never waits. Microsoft states that the first site permissions report takes up to five days
and later ones up to 24 hours, and that a site permissions report can be generated again only once
every 30 days. A finished report is never requested again by this script, however old it is.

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
        if ($finished) {
            Export-SPODataAccessGovernanceInsight -ReportID $finished.ReportId -DownloadPath $evidenceFolder
            $outcome.Action = 'Downloaded'
            $outcome.Detail = "Report of $($finished.CreatedDateTime) saved in the evidence folder."
        }
        elseif ($existing.Count -gt 0) {
            $outcome.Action = 'Still being generated'
            $outcome.Detail = "Status: $(($existing | ForEach-Object { $_.Status } | Select-Object -Unique) -join ', '). Run this script again later."
        }
        else {
            $arguments = @{ ReportEntity = $report.Entity; ReportType = 'Snapshot' }
            if ($report.Workload) { $arguments.Workload = $report.Workload }
            foreach ($key in $report.Extra.Keys) { $arguments[$key] = $report.Extra[$key] }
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

Write-Step 'Step 4 of 4: summary'
$summary | Format-Table Report, Action -AutoSize | Out-String | Write-Host
Write-Host "Evidence folder: $evidenceFolder"
if ($summary | Where-Object { $_.Action -in 'Requested', 'Still being generated' }) {
    Write-Host 'Some reports are not ready. Microsoft: the first site permissions report takes up to five days, later ones up to 24 hours.' -ForegroundColor Yellow
}
if ($summary | Where-Object { $_.Action -in 'Failed', 'Not done' }) {
    Write-Host 'Some reports could not be handled; see the lines above. You can also download them by hand: SharePoint admin center > Reports > Data access governance.' -ForegroundColor Yellow
}
