# Combining the rows of two passes of one assessment.
#
# SharePoint Online and Exchange Online cannot always sign in inside the same PowerShell process (their
# modules carry different copies of the same sign-in library). The run script then runs the SharePoint
# checks in a process of their own and combines the rows here.

function Test-CopilotReadinessRowRan {
    <#
    .SYNOPSIS
        Says whether a result row comes from a check that could run.

    .DESCRIPTION
        A check that could not run (a service was not connected, a role or license was missing, an error) is
        reported as Investigate with text that starts "To verify: this test could not run". Skipped, Error
        and NotRun rows did not run either.

    .PARAMETER Row
        A result row with Result and Detail.

    .EXAMPLE
        Test-CopilotReadinessRowRan -Row $row

        Returns $true when the check ran.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [object] $Row
    )

    $result = "$($Row.Result)"
    if ($result -in '', 'Skipped', 'Error', 'NotRun') { return $false }
    return -not ("$($Row.Detail)" -match '^To verify: this test could not run')
}

function Merge-CopilotReadinessRow {
    <#
    .SYNOPSIS
        Combines the result rows of the main pass with those of a second pass.

    .DESCRIPTION
        For each check of the main pass: when it could not run there and did run in the other pass, the
        other pass's row is taken. Every other row stays as the main pass has it. A check that only the
        other pass returned is not added, so both passes must run the same pack.

    .PARAMETER Main
        The rows of the main pass.

    .PARAMETER Other
        The rows of the other pass.

    .EXAMPLE
        $merged = Merge-CopilotReadinessRow -Main $rows -Other $sharePointRows

        $merged.Row holds the combined rows and $merged.TakenId the IDs taken from the other pass.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]] $Main,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]] $Other
    )

    $byId = @{}
    foreach ($entry in $Other) { if ($entry -and $entry.Id) { $byId["$($entry.Id)"] = $entry } }
    $taken = [System.Collections.Generic.List[string]]::new()
    $combined = foreach ($entry in $Main) {
        $candidate = $byId["$($entry.Id)"]
        if ($candidate -and -not (Test-CopilotReadinessRowRan -Row $entry) -and (Test-CopilotReadinessRowRan -Row $candidate)) {
            $taken.Add("$($entry.Id)")
            $candidate
        } else {
            $entry
        }
    }
    [pscustomobject]@{ Row = @($combined); TakenId = $taken.ToArray() }
}
