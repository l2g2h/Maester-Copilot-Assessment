function Test-CopilotReadinessUnlabeledStorage {
    <#
    .SYNOPSIS
    Reports how much SharePoint storage sits on sites with no sensitivity label. For information.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4020',
        Title = 'SharePoint storage on sites with no sensitivity label.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Sensitivity labels',
        Area = 'Data security and governance',
        ResourceType = 'Site',
        Severity = 'Info',
        Tag = 'Information',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        $source = Get-CopilotReadinessSiteSource
        if (-not $source.Available) { Write-CopilotReadinessSiteSourceMissing -Source $source; return $false }
        $sites = @($source.Sites)
        if ($sites.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'The site list is empty, so there is nothing to measure.'
            return $null
        }
        $total = 0.0
        $unlabeled = 0.0
        foreach ($site in $sites) {
            $size = [double]$site.StorageUsageCurrent
            $total += $size
            if (-not (Test-CopilotReadinessSiteLabeled -Site $site)) { $unlabeled += $size }
        }
        $percent = if ($total -gt 0) { [math]::Round(100.0 * $unlabeled / $total, 1) } else { 0 }
        $text = "For information. $percent% of SharePoint storage sits on sites with no sensitivity label: $([math]::Round($unlabeled / 1024, 1)) GB of $([math]::Round($total / 1024, 1)) GB across $($sites.Count) sites."
        $text += "`n`n$($source.Note)"
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
