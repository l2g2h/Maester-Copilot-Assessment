<#
.SYNOPSIS
Checks how the rows of two passes of one assessment are combined.

.DESCRIPTION
No tenant is contacted and Maester is not needed. Uses made-up rows.

.EXAMPLE
./tests/RunMerge.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Path $PSScriptRoot -Parent) 'report/CopilotRunMerge.ps1')
$failures = [System.Collections.Generic.List[string]]::new()
function Assert-That {
    param([bool] $Condition, [string] $Message)
    if ($Condition) { Write-Host "  ok    $Message" } else { Write-Host "  FAIL  $Message" -ForegroundColor Red; $failures.Add($Message) }
}
function Get-SampleRow {
    param([string] $Id, [string] $Result, [string] $Detail)
    [pscustomobject]@{ Id = $Id; Result = $Result; Detail = $Detail }
}

$couldNotRun = 'To verify: this test could not run. Not connected to SharePoint Online.'
$main = @(
    (Get-SampleRow 'MP.COPILOT.2001' 'Failed' 'No policy requires multifactor authentication.'),
    (Get-SampleRow 'MP.COPILOT.4008' 'Investigate' $couldNotRun),
    (Get-SampleRow 'MP.COPILOT.4009' 'Investigate' $couldNotRun),
    (Get-SampleRow 'MP.COPILOT.4021' 'Passed' 'The audit log is on.'),
    (Get-SampleRow 'MP.COPILOT.1002' 'Investigate' 'To verify: this test reads the usage report and did not find it.')
)
$other = @(
    (Get-SampleRow 'MP.COPILOT.2001' 'Passed' 'A different answer that must not win.'),
    (Get-SampleRow 'MP.COPILOT.4008' 'Failed' 'External sharing is set to Anyone.'),
    (Get-SampleRow 'MP.COPILOT.4009' 'Investigate' $couldNotRun),
    (Get-SampleRow 'MP.COPILOT.4021' 'Investigate' 'To verify: this test could not run. Not connected to Exchange Online.'),
    (Get-SampleRow 'MP.COPILOT.1002' 'Passed' 'A different answer that must not win.'),
    (Get-SampleRow 'MP.COPILOT.9999' 'Passed' 'A check the main pass does not have.')
)
$merged = Merge-CopilotReadinessRow -Main $main -Other $other
$byId = @{}
foreach ($row in $merged.Row) { $byId[$row.Id] = $row }

Assert-That ($merged.Row.Count -eq 5) 'the combined set has the checks of the main pass, no more'
Assert-That ($byId['MP.COPILOT.4008'].Result -eq 'Failed') 'a check that could not run in the main pass and ran in the other is taken from the other'
Assert-That ($byId['MP.COPILOT.4009'].Result -eq 'Investigate') 'a check that ran in neither pass stays could-not-run'
Assert-That ($byId['MP.COPILOT.2001'].Result -eq 'Failed') 'a check that ran in the main pass keeps the main pass''s answer'
Assert-That ($byId['MP.COPILOT.4021'].Result -eq 'Passed') 'a check that ran only in the main pass is kept'
Assert-That ($byId['MP.COPILOT.1002'].Detail -match '^To verify: this test reads') 'a missing export is not a could-not-run row and is kept'
Assert-That (($merged.TakenId -join ',') -eq 'MP.COPILOT.4008') 'the IDs taken from the other pass are reported'
Assert-That (-not (Test-CopilotReadinessRowRan -Row (Get-SampleRow 'X' 'Skipped' ''))) 'a skipped row did not run'
$empty = Merge-CopilotReadinessRow -Main $main -Other @()
Assert-That ($empty.Row.Count -eq 5 -and $empty.TakenId.Count -eq 0) 'an empty other pass changes nothing'

if ($failures.Count -gt 0) { throw "Run merge: $($failures.Count) check(s) failed." }
Write-Host 'Run merge: every check passed.'
