function Get-CopilotReadinessSite {
    <#
    .SYNOPSIS
    Returns the tenant's SharePoint sites, without OneDrive and system sites.

    .DESCRIPTION
    Reads the site list once with Get-PnPTenantSite, through the SharePoint connection Maester already
    holds, and keeps it for 30 minutes so the pack's site checks report on the same list. OneDrive
    sites are not requested. Redirect sites and SharePoint's own system sites are left out.

    .OUTPUTS
    Site objects as Get-PnPTenantSite returns them.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    $fresh = $script:CopilotReadinessSiteCache -and ((Get-Date) - $script:CopilotReadinessSiteCacheTime).TotalMinutes -lt 30
    if (-not $fresh) {
        $systemTemplates = @('RedirectSite#0', 'SPSMSITEHOST#0', 'SRCHCEN#0', 'APPCATALOG#0', 'POINTPUBLISHINGHUB#0', 'EDISC#0')
        # PnP documents that not every attribute is filled in unless -Detailed is given, so that is the default here.
        # The setting CopilotReadiness.FastSiteList turns it off for a quicker, less complete read.
        $fast = [bool](Get-MtSetting -Name 'CopilotReadiness.FastSiteList' -Default $false)
        $all = @(Get-PnPTenantSite -Detailed:(-not $fast) -ErrorAction Stop)
        $script:CopilotReadinessSiteCache = @($all | Where-Object { "$($_.Template)" -notin $systemTemplates })
        $script:CopilotReadinessSiteCacheTime = Get-Date
    }
    @($script:CopilotReadinessSiteCache)
}
