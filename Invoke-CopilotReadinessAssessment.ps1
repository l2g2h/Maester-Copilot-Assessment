#Requires -Version 7.4
<#
.SYNOPSIS
Runs the Microsoft 365 Copilot readiness pack and writes the results to an Output folder.

.DESCRIPTION
Loads Maester, signs in (unless -SkipConnect), runs every test of this pack and writes the results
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

.PARAMETER MaesterPath
Path to Maester.psd1, or to a clone of Maester (its powershell\Maester.psd1 is used).

.PARAMETER Service
Services to sign in to. Graph is enough for the licensing and identity tests. Add ExchangeOnline and
SecurityCompliance for the mailbox, label, DLP, retention, audit and Insider Risk tests, and
SharePointOnline (with -SharePointClientId) for the SharePoint tests. Tests whose service is not
connected are reported as Skipped.

.PARAMETER SharePointClientId
Client ID of the app registration used for the SharePoint (PnP PowerShell) sign-in.

.PARAMETER SharePointAdminUrl
SharePoint admin URL, when it cannot be found automatically.

.PARAMETER TenantId
Tenant to sign in to. Optional.

.PARAMETER SkipConnect
Do not sign in; use the connections the session already has.

.PARAMETER ExcludeManual
Leave out the manual checks (tag Manual).

.EXAMPLE
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1

Signs in to Microsoft Graph and writes the results to .\Output\<time stamp>.

.EXAMPLE
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Service Graph, ExchangeOnline, SecurityCompliance

Also runs the tests that need Exchange Online and Security & Compliance PowerShell.
#>
[CmdletBinding()]
param(
    [string] $OutputPath = (Join-Path (Get-Location) 'Output'),
    [string] $MaesterPath,
    [string[]] $Service = @('Graph'),
    [string] $SharePointClientId,
    [string] $SharePointAdminUrl,
    [string] $TenantId,
    [switch] $SkipConnect,
    [switch] $ExcludeManual
)

$ErrorActionPreference = 'Stop'
$packPath = Join-Path $PSScriptRoot 'copilot-readiness'

# ---- Find and load Maester ----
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
if ($manifest) { Import-Module $manifest -Force }
elseif (-not (Get-Module -Name Maester)) { Import-Module Maester }

$maester = Get-Module -Name Maester | Select-Object -First 1
if (-not $maester) { throw 'Maester could not be loaded. Pass -MaesterPath with the path to a clone of Maester.' }
if ($maester.Version -lt [version]'3.0') { throw "This pack needs Maester 3.0 or later; version $($maester.Version) was loaded from $($maester.ModuleBase). Pass -MaesterPath with the path to a newer copy." }
Write-Host "Maester $($maester.Version) from $($maester.ModuleBase)"

# ---- Sign in ----
if (-not $SkipConnect) {
    $connect = @{ Service = $Service; IncludePreview = $true }
    if ($TenantId) { $connect.TenantId = $TenantId }
    if ($SharePointClientId) { $connect.SharePointClientId = $SharePointClientId }
    if ($SharePointAdminUrl) { $connect.SharePointAdminUrl = $SharePointAdminUrl }
    Write-Host "Signing in to: $($Service -join ', ')"
    Connect-Maester @connect
}

# ---- Run the pack ----
Write-Host "Running the pack in $packPath"
$rows = @(Invoke-MtTest -Path $packPath)
if ($ExcludeManual) { $rows = @($rows | Where-Object { @($_.Tag) -notcontains 'Manual' }) }
if ($rows.Count -eq 0) { throw 'The pack returned no results. Run Test-MtPack on the pack folder to see why.' }

$flat = foreach ($row in ($rows | Sort-Object Id)) {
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
    }
}

# ---- Write the results ----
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
Write-Host "Results written to $runFolder"
