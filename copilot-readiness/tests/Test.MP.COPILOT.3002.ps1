function Test-CopilotReadinessCandidateChannel {
    <#
    .SYNOPSIS
    The users Microsoft suggests for a Copilot licence next are on an update channel that can receive Copilot.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.3002',
        Title = 'Suggested Copilot candidates are on an eligible Microsoft 365 Apps update channel.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Microsoft 365 Apps',
        Area = 'Device, app, and network readiness',
        ResourceType = 'User',
        Severity = 'Medium',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Share of suggested candidates on an eligible channel at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMinimumPercent = 80,

        # Share of suggested candidates on an eligible channel at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMinimumPercent = 50
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotReadiness'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }

        $candidates = @($evidence.Rows | Where-Object {
                (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^hascopilotlicen[sc]e(been)?assigned$' -As Flag) -eq $false -and
                (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Suggested candidate for Copilot' -As Flag) -eq $true
            })
        if ($candidates.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The readiness report ($($evidence.File)) suggests no unlicensed user as a candidate, so there is nothing to measure."
            return $null
        }
        $eligible = @($candidates | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Uses eligible update channel' -As Flag) -eq $true }).Count
        $percent = [math]::Round(100.0 * $eligible / $candidates.Count, 1)
        $band = Get-CopilotReadinessBand -Value $percent -PassMark $PassMinimumPercent -InvestigateMark $InvestigateMinimumPercent -HigherIsBetter

        $text = switch ($band) {
            'Passed' { "Well done. $percent% of the suggested candidates are on an eligible update channel ($eligible of $($candidates.Count)). Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
            'Investigate' { "To look into. $percent% of the suggested candidates are on an eligible update channel ($eligible of $($candidates.Count)). Move the others to an eligible channel before licensing them. Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
            default { "$percent% of the suggested candidates are on an eligible update channel ($eligible of $($candidates.Count)). Move the others to an eligible channel before licensing them. Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
        }
        $text += "`n`nSource: $($evidence.File), $(@($evidence.Rows).Count) rows."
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
