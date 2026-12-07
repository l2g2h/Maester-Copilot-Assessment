function Write-CopilotReadinessSiteSourceMissing {
    <#
    .SYNOPSIS
    Records an Investigate result for a site test that had neither a SharePoint connection nor the Active sites export.

    .DESCRIPTION
    A test that could not run is an open item, not a skipped one: the result is Investigate and names
    both ways to give the test its data. The test then returns $false.

    .PARAMETER Source
    The object Get-CopilotReadinessSiteSource returned.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [object] $Source
    )

    $text = "To verify: this test could not run. It needs the list of SharePoint sites and found neither of its two sources.`n`n"
    $text += "- **Live:** run the assessment with SharePoint Online among the services (``-Service Graph, SharePointOnline -SharePointClientId <app ID>``).`n"
    $text += "- **Export:** $($Source.Evidence.Portal), saved as a .csv file in the evidence folder ``$($Source.Evidence.Folder)``. The file name does not matter.`n"
    if ($Source.Evidence.Note) { $text += "`n$($Source.Evidence.Note)" }
    Add-MtTestResultDetail -Investigate -Result $text
}
