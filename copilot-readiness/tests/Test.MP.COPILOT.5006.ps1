function Test-CopilotReadinessAgentSetting {
    <#
    .SYNOPSIS
    Manual check: who can use, share and add agents has been decided.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5006',
        Title = 'Who can use and share agents is set deliberately.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Agents',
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
    $text += "In the Microsoft 365 admin center, open **Agents** > **Settings** and note the value of each of these, and whether someone chose it:`n"
    $text += "`n"
    $text += "- **Agent and plugin access**: which kinds of agents and plugins are permitted.`n"
    $text += "- **Sharing**: who can share agents, and how.`n"
    $text += "- **User access**: which users or groups can use agents and plugins.`n"
    $text += "`n"
    $text += 'Keep a screenshot of each setting with the assessment records.'
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
