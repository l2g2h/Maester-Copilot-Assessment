function Test-CopilotReadinessRestrictedContentDiscovery {
    <#
    .SYNOPSIS
    Lists the sites that Restricted Content Discovery keeps out of Copilot. For information.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4010',
        Title = 'Sites that use Restricted Content Discovery.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Restricted Content Discovery',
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
        if (-not (Test-CopilotReadinessService -Service 'SharePointOnline')) { return $false }

        $sites = @(Get-CopilotReadinessSite)
        if ($sites.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'The site list is empty, so there is nothing to measure.'
            return $null
        }
        $hasProperty = @($sites | Where-Object { $_.PSObject.Properties['RestrictContentOrgWideSearch'] }).Count -gt 0
        if (-not $hasProperty) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'The site list from this version of the SharePoint connection does not report the Restricted Content Discovery setting (RestrictContentOrgWideSearch). Check it in the SharePoint admin center or with Get-SPOSite.'
            return $null
        }
        $restricted = @($sites | Where-Object { $_.RestrictContentOrgWideSearch -eq $true })
        $text = "For information. $($restricted.Count) of $($sites.Count) SharePoint sites use Restricted Content Discovery, which keeps their content out of Copilot and organisation-wide search."
        if ($restricted.Count -gt 0) {
            $rows = foreach ($site in ($restricted | Sort-Object Url | Select-Object -First 50)) { "| $($site.Url) |" }
            $text += "`n`n| Site |`n| --- |`n" + ($rows -join "`n")
        }
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
