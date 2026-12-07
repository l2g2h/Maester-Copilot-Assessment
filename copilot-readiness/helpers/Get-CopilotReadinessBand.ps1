function Get-CopilotReadinessBand {
    <#
    .SYNOPSIS
    Grades a measured value into one of three bands: Passed, Investigate or Failed.

    .DESCRIPTION
    A test with a pass mark and an investigate mark uses this so every such test grades the same way.
    With -HigherIsBetter a value at or above the pass mark is Passed, at or above the investigate mark
    is Investigate, and below it is Failed. Without it the comparison is reversed: at or below the pass
    mark is Passed, at or below the investigate mark is Investigate, above it is Failed.

    The marks are this pack's conventions and are parameters of each test, so they can be changed for
    a run with a TestSettings row or with -Parameter.

    .EXAMPLE
    Get-CopilotReadinessBand -Value 87 -PassMark 95 -InvestigateMark 80 -HigherIsBetter

    Returns Investigate.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [double] $Value,

        [Parameter(Mandatory)]
        [double] $PassMark,

        [Parameter(Mandatory)]
        [double] $InvestigateMark,

        [switch] $HigherIsBetter
    )

    if ($HigherIsBetter) {
        if ($Value -ge $PassMark) { return 'Passed' }
        if ($Value -ge $InvestigateMark) { return 'Investigate' }
        return 'Failed'
    }
    if ($Value -le $PassMark) { return 'Passed' }
    if ($Value -le $InvestigateMark) { return 'Investigate' }
    'Failed'
}
