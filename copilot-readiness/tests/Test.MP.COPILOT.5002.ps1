function Test-CopilotReadinessCopilotSetting {
    <#
    .SYNOPSIS
    Manual check: the Copilot settings in the Microsoft 365 admin center have been reviewed.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5002',
        Title = 'Copilot settings in the Microsoft 365 admin center are reviewed.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Administration',
        Area = 'Copilot administration and agents',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Tag = 'Manual',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $text = "To verify by hand. This pack has no way to read these settings.`n`n"
    $text += "In the Microsoft 365 admin center, open **Copilot** > **Settings** and go through each setting. For each one, note the value and whether someone chose it or it is the default. In particular:`n"
    $text += "`n"
    $text += "- **Pin Microsoft Copilot Chat**: who gets Copilot Chat pinned in the Microsoft 365 apps.`n"
    $text += "- The settings for web search in Copilot Chat.`n"
    $text += "- The **Agents** controls under data access.`n"
    $text += "`n"
    $text += 'Keep a screenshot of the settings page with the assessment records.'
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
