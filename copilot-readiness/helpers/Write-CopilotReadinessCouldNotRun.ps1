function Write-CopilotReadinessCouldNotRun {
    <#
    .SYNOPSIS
    Records an Investigate result for a test that ended in an error.

    .DESCRIPTION
    This pack's rule: a test that could not run is an open item for a person, never an Error row that
    reads like a fault of the tenant and never a Skipped row. Each test of this pack runs its body
    inside try and calls this helper from catch; the test then returns $false.

    A skip is passed on, not reported: Maester skips a test by throwing, so a test that reports
    "nothing to judge" from inside its try block reaches the catch too.

    The result text starts with "To verify: this test could not run". Tools that read the results
    (the Word export, for example) recognise a could-not-run row by those words: do not change them.

    The error message is shown as Microsoft or PowerShell gave it. It stays in the local results;
    it can name a user or a site, so treat the results as tenant data.

    .PARAMETER ErrorRecord
    The error caught, $_ inside catch.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [System.Management.Automation.ErrorRecord] $ErrorRecord
    )

    # Maester skips a test by throwing. A test that skips from inside its try block lands here; that is a
    # skip (nothing to judge), not an error, and its detail is already recorded. Pass it on unchanged.
    $errorId = "$($ErrorRecord.FullyQualifiedErrorId)"
    if ($errorId -match '^(PesterTestSkipped|PesterTestInconclusive|PesterTestPending|MaesterTestSkipped)') { throw $ErrorRecord }

    # An error message can quote a file path; shorten it so the result does not show the PC's user name.
    $message = Hide-CopilotReadinessLocalPath -Text "$($ErrorRecord.Exception.Message)".Trim()
    $text = "To verify: this test could not run. It ended in an error while reading its data.`n`n"
    $text += "- Error: $message`n"
    if ($ErrorRecord.InvocationInfo -and $ErrorRecord.InvocationInfo.MyCommand) { $text += "- Command: $($ErrorRecord.InvocationInfo.MyCommand.Name)`n" }
    $text += "`nCommon causes: the account lacks the role or permission this test needs, the service session expired, or the service refused the request. Check the account's roles, connect again and run the assessment again. If the same error returns, report it with this text."
    Add-MtTestResultDetail -Investigate -Result $text
}
