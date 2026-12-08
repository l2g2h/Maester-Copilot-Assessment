function Test-CopilotReadinessSiteLabelCoverage {
    <#
    .SYNOPSIS
    Most SharePoint sites carry a sensitivity label.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4013',
        Title = 'SharePoint sites carry a sensitivity label.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Sensitivity labels',
        Area = 'Data security and governance',
        ResourceType = 'Site',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Share of sites that must carry a label for the test to pass. The pack's own convention, not a Microsoft limit.
        [ValidateRange(1, 100)]
        [int] $MinimumLabeledPercent = 50
    )

    try {
        $source = Get-CopilotReadinessSiteSource
        if (-not $source.Available) { Write-CopilotReadinessSiteSourceMissing -Source $source; return $false }
        $sites = @($source.Sites)
        if ($sites.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'The site list is empty, so there is nothing to measure.'
            return $null
        }
        $labeled = @($sites | Where-Object { Test-CopilotReadinessSiteLabeled -Site $_ }).Count
        $percent = [math]::Round(100.0 * $labeled / $sites.Count, 1)
        $passed = $percent -ge $MinimumLabeledPercent
        $text = if ($passed) { "Well done. $percent% of SharePoint sites carry a sensitivity label ($labeled of $($sites.Count))." }
        else { "Only $percent% of SharePoint sites carry a sensitivity label ($labeled of $($sites.Count)). The pass mark is $MinimumLabeledPercent%." }
        $text += "`n`n$($source.Note)"
        Add-MtTestResultDetail -Result $text
        return $passed
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
