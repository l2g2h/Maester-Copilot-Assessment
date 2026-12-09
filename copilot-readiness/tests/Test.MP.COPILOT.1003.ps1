function Test-CopilotReadinessCandidate {
    <#
    .SYNOPSIS
    Counts the users without a Copilot licence that Microsoft's readiness report suggests as candidates. For information.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1003',
        Title = 'Users Microsoft suggests as candidates for a Copilot licence.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Licensing',
        Area = 'Licensing and prerequisites',
        ResourceType = 'User',
        Severity = 'Info',
        Tag = ('Information', 'Evidence'),
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotReadiness'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -eq 0 -or $null -eq ($rows[0].PSObject.Properties | Where-Object { (ConvertTo-CopilotReadinessColumnKey $_.Name) -eq 'suggestedcandidateforcopilot' })) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The readiness report ($($evidence.File)) has no rows or no 'Suggested candidate for Copilot' column."
            return $null
        }

        $unlicensed = @($rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^hascopilotlicen[sc]e(been)?assigned$' -As Flag) -eq $false })
        $candidates = @($unlicensed | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Suggested candidate for Copilot' -As Flag) -eq $true })

        $text = "For information. Microsoft's readiness report suggests $($candidates.Count) of $($unlicensed.Count) users without a Copilot licence as candidates for one."
        $text += "`n`nSource: $($evidence.File), $($rows.Count) rows."
        if ($evidence.Note) { $text += " $($evidence.Note)" }
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
