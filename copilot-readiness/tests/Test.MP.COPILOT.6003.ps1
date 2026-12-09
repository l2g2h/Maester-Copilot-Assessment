function Test-CopilotReadinessUsageSpread {
    <#
    .SYNOPSIS
    Copilot use is spread across the licensed users instead of resting on a few of them.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.6003',
        Title = 'Copilot use is spread across users.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Adoption',
        Area = 'Adoption and operating model',
        ResourceType = 'User',
        Severity = 'Low',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Largest share of all prompts made by the busiest tenth of licensed users at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMaximumPercent = 50,

        # Largest share of all prompts made by the busiest tenth of licensed users at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMaximumPercent = 70,

        # Fewer licensed users than this is too few to measure a spread.
        [ValidateRange(2, 1000)]
        [int] $MinimumUsers = 10
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotUsage'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -lt $MinimumUsers) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The usage report ($($evidence.File)) lists $($rows.Count) licensed users; a spread is measured from $MinimumUsers."
            return $null
        }

        $prompts = @($rows | ForEach-Object { $n = Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^promptssubmitted(forallapps|anyapp)$' -As Number; if ($null -eq $n) { 0.0 } else { $n } } | Sort-Object -Descending)
        $total = ($prompts | Measure-Object -Sum).Sum
        if (-not $total) {
            Add-MtTestResultDetail -Result "The report shows no prompts from any of the $($rows.Count) Copilot licensed users.`n`nSource: $($evidence.File), $($rows.Count) rows."
            return $false
        }
        $topCount = [math]::Max(1, [int][math]::Ceiling($rows.Count / 10.0))
        $topSum = ($prompts | Select-Object -First $topCount | Measure-Object -Sum).Sum
        $percent = [math]::Round(100.0 * $topSum / $total, 1)
        $band = Get-CopilotReadinessBand -Value $percent -PassMark $PassMaximumPercent -InvestigateMark $InvestigateMaximumPercent

        $text = switch ($band) {
            'Passed' { "Well done. The busiest tenth of licensed users ($topCount of $($rows.Count)) account for $percent% of all prompts. Marks: passed at $PassMaximumPercent% or less, failed above $InvestigateMaximumPercent%." }
            'Investigate' { "To look into. The busiest tenth of licensed users ($topCount of $($rows.Count)) account for $percent% of all prompts, so use rests on a few people. Marks: passed at $PassMaximumPercent% or less, failed above $InvestigateMaximumPercent%." }
            default { "The busiest tenth of licensed users ($topCount of $($rows.Count)) account for $percent% of all prompts, so use rests on a few people. Marks: passed at $PassMaximumPercent% or less, failed above $InvestigateMaximumPercent%." }
        }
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
