function Test-CopilotReadinessSiteLabeled {
    <#
    .SYNOPSIS
    Returns $true when a site object carries a sensitivity label.

    .PARAMETER Site
    A site object from Get-CopilotReadinessSite.

    .OUTPUTS
    Boolean.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [object] $Site
    )

    $label = "$($Site.SensitivityLabel)".Trim()
    return ($label -and $label -ne '00000000-0000-0000-0000-000000000000')
}
