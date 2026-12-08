function Test-CopilotReadinessInactiveSite {
    <#
    .SYNOPSIS
    Few SharePoint sites are inactive but still hold content.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4018',
        Title = 'Few SharePoint sites are inactive and still hold content.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'SharePoint site lifecycle',
        Area = 'Data security and governance',
        ResourceType = 'Site',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # A site with no content change for this many days counts as inactive. The pack's own convention.
        [ValidateRange(30, 3650)]
        [int] $InactiveDays = 365,

        # Largest share of sites that may be inactive for the test to pass. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $MaximumInactivePercent = 20
    )

    try {
        $source = Get-CopilotReadinessSiteSource
        if (-not $source.Available) { Write-CopilotReadinessSiteSourceMissing -Source $source; return $false }
        $sites = @($source.Sites)
        if ($sites.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'The site list is empty, so there is nothing to measure.'
            return $null
        }
        $cutoff = (Get-Date).AddDays(-$InactiveDays)
        $inactive = @($sites | Where-Object { $_.LastContentModifiedDate -and ([datetime]$_.LastContentModifiedDate) -lt $cutoff -and [double]$_.StorageUsageCurrent -gt 0 })
        $percent = [math]::Round(100.0 * $inactive.Count / $sites.Count, 1)
        $passed = $percent -le $MaximumInactivePercent

        $text = "$($inactive.Count) of $($sites.Count) SharePoint sites ($percent%) have had no content change for $InactiveDays days and still hold content. The pass mark is $MaximumInactivePercent% or less."
        if ($inactive.Count -gt 0) {
            $top = @($inactive | Sort-Object { [double]$_.StorageUsageCurrent } -Descending | Select-Object -First 20)
            $rows = foreach ($site in $top) { "| $($site.Url) | $(([datetime]$site.LastContentModifiedDate).ToString('yyyy-MM-dd')) | $([math]::Round([double]$site.StorageUsageCurrent)) |" }
            $text += "`n`nThe largest $($top.Count):`n`n| Site | Last change or activity | Storage (MB) |`n| --- | --- | --- |`n" + ($rows -join "`n")
        }
        $text += "`n`n$($source.Note)"
        Add-MtTestResultDetail -Result $text
        return $passed
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
