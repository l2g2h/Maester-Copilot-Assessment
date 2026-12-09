function Test-CopilotReadinessEveryoneGrant {
    <#
    .SYNOPSIS
    Items are not shared with the "Everyone" group.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4006',
        Title = 'Items shared with "Everyone".',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Oversharing',
        Area = 'Data security and governance',
        ResourceType = 'Site',
        Severity = 'Medium',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Largest number of such grants at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100000000)]
        [int] $PassMaximum = 0,

        # Largest number of such grants at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100000000)]
        [int] $InvestigateMaximum = 10
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'SharedWithEveryone'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        # An empty report is a good result here: nothing is shared with the group.
        $value = $rows.Count
        $finding = "The report lists $value grants to the 'Everyone' group."
        $band = Get-CopilotReadinessBand -Value $value -PassMark $PassMaximum -InvestigateMark $InvestigateMaximum
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }
        $passText = if ($PassMaximum -eq 0) { 'none' } else { "$PassMaximum or less" }
        $text += " Marks: passed at $passText, failed above $InvestigateMaximum."
        $text += "`n`nSource: $($evidence.File), $($rows.Count) rows."
        if ($evidence.Note) { $text += " $($evidence.Note)" }
        if ($band -eq 'Investigate') {
            Add-MtTestResultDetail -Investigate -Result $text
            return $false
        }
        Add-MtTestResultDetail -Result $text
        return ($band -eq 'Passed')
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
