function Test-CopilotReadinessSiteAccessPolicy {
    <#
    .SYNOPSIS
    Manual check: restricted access control and site lifecycle policies are in use where needed.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4011',
        Title = 'Restricted access control and site lifecycle policies are reviewed.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'SharePoint Advanced Management',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Tag = 'Manual',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $text = "To verify by hand. This pack has no way to read these settings.`n`n"
    $text += "In the SharePoint admin center, check:`n`n"
    $text += "- **Policies** > **Site lifecycle management**: whether inactive site and site ownership policies exist and are active.`n"
    $text += "- For the sites that hold the most sensitive content: whether restricted access control limits them to a named group (site **Settings** in **Active sites**).`n`n"
    $text += 'Keep a screenshot of each with the assessment records.'
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
