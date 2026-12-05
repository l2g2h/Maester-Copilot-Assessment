function Write-CopilotReadinessEvidenceMissing {
    <#
    .SYNOPSIS
    Records an Investigate result that says which export a test needs and where to get it.

    .DESCRIPTION
    Called by a test when Get-CopilotReadinessEvidence did not find its file. The test then returns $false.
    The result is Investigate, not Skipped, so a missing export stays on the list of open items.

    .PARAMETER Evidence
    The object Get-CopilotReadinessEvidence returned.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [object] $Evidence
    )

    $text = "To verify: this test reads the **$($Evidence.Title)**, exported from a Microsoft admin center, and did not find it.`n`n"
    if ($Evidence.Note) { $text += "$($Evidence.Note)`n`n" }
    $text += "1. Export it: $($Evidence.Portal).`n"
    $text += "2. Save the .csv file in the evidence folder: ``$($Evidence.Folder)``. The file name does not matter.`n"
    $text += "3. Run the assessment again.`n`n"
    $text += "[About this report]($($Evidence.Link))"
    Add-MtTestResultDetail -Investigate -Result $text
}
