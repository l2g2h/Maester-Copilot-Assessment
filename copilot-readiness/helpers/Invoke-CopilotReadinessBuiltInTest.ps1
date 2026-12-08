function Invoke-CopilotReadinessBuiltInTest {
    <#
    .SYNOPSIS
    Runs one or more of Maester's built-in tests and reports their outcome as the calling test's result.

    .DESCRIPTION
    Maester already checks many settings that matter for Microsoft 365 Copilot. Instead of writing
    those checks a second time, a test in this pack calls this helper with the IDs of Maester's tests.
    The helper runs them through Maester's engine (Invoke-MtTest -Id, the supported way for a pack
    test to call a built-in test), which applies each test's own connection and licence requirements.

    With several IDs the worst outcome wins: any failure fails the calling test, otherwise any
    Investigate makes it Investigate, otherwise it passes when at least one test passed. Tests that
    could not run are listed; when none could run the calling test is skipped with their reasons.

    .PARAMETER Id
    The IDs of Maester's built-in tests, for example MT.1174.

    .OUTPUTS
    $true when the outcome is a pass, $false when it is a failure or needs investigation, nothing when skipped.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [string[]] $Id,

        # For Maester tests that skip only when they could not read their data (the Copilot Studio agent tests):
        # any skip then counts as could not run and gives Investigate.
        [switch] $SkipMeansCouldNotRun
    )

    $failed = 0
    $investigate = 0
    $passed = 0
    $sections = [System.Collections.Generic.List[string]]::new()
    $notRun = [System.Collections.Generic.List[string]]::new()
    # Could not run: a service is not connected, or the test ended in an error. That is an open item (Investigate).
    # Anything else that kept a test from running (a licence the tenant lacks, nothing to judge) stays Skipped.
    $couldNotRun = 0
    # A wrapped test Maester skipped because the tenant lacks a licence (its reason codes start with NotLicensed).
    $licenceMissing = 0

    foreach ($testId in $Id) {
        $row = @(Invoke-MtTest -Id $testId) | Select-Object -First 1
        if (-not $row) {
            $notRun.Add("$testId was not found; this pack needs a Maester version that includes it")
            continue
        }
        $detail = "$($row.ResultDetail.TestResult)".Trim()
        if (-not $detail) { $detail = "$($row.ReasonDetail)".Trim() }
        $outcome = "$($row.Result)"
        if ($outcome -eq 'Passed') { $passed++ }
        elseif ($outcome -eq 'Failed') { $failed++ }
        elseif ($outcome -eq 'Investigate') { $investigate++ }
        else {
            # Maester's own reason often starts with the outcome word ("Skipped. Not connected ..."); do not say it twice.
            $why = ($detail -replace "^\s*$([regex]::Escape($outcome))\.?\s*", '').Trim()
            $reason = "$testId was $($outcome.ToLower())"
            if ($outcome -notin 'Skipped', 'NotRun') { $reason = "$testId ended as $outcome" }
            if ($why) { $reason += ": $why" }
            if ($SkipMeansCouldNotRun -or "$($row.ReasonCode)" -in 'ServiceNotConnected', 'OptInServiceNotConnected', 'TestError' -or $outcome -eq 'Error') { $couldNotRun++ }
            elseif ("$($row.ReasonCode)" -like 'NotLicensed*') { $licenceMissing++ }
            $notRun.Add($reason)
            continue
        }
        $sections.Add("**$testId** ($($row.Title)): **$($row.Result)**`n`n$detail")
    }

    if (($failed + $investigate + $passed) -eq 0) {
        if ($couldNotRun -gt 0) {
            $text = "To verify: this test could not run, because Maester's own test could not run.`n`n" + (($notRun | ForEach-Object { "- $_" }) -join "`n")
            $text += "`n`nWhere a service is named above, run the assessment with it in ``-Service`` and run again."
            Add-MtTestResultDetail -Investigate -Result $text
            return $false
        }
        if ($licenceMissing -gt 0) {
            Write-CopilotReadinessLicenceMissing -Kind Security -Detail ("Maester's own test did not run: " + ($notRun -join ' | '))
            return $false
        }
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason ("Maester's own test did not run: " + ($notRun -join ' | '))
        return $null
    }

    $text = "Result of Maester's own tests:`n`n" + ($sections -join "`n`n")
    if ($notRun.Count -gt 0) {
        $text += "`n`nNot run:`n`n" + (($notRun | ForEach-Object { "- $_" }) -join "`n")
    }

    if ($failed -gt 0) {
        Add-MtTestResultDetail -Result $text
        return $false
    }
    # Part of what this test covers could not run, so a pass on the rest cannot stand as a pass.
    if ($investigate -gt 0 -or $couldNotRun -gt 0 -or $licenceMissing -gt 0) {
        Add-MtTestResultDetail -Investigate -Result $text
        return $false
    }
    Add-MtTestResultDetail -Result $text
    return $true
}
