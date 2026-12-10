function Test-CopilotReadinessGovernanceModel {
    <#
    .SYNOPSIS
    Manual check: the organisation has decided who governs Copilot and AI use.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.6006',
        Title = 'An operating model for governing Copilot and AI use is defined.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Adoption',
        Area = 'Adoption and operating model',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Tag = 'Manual',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $text = "To verify by hand. This is a question about the organisation, not a setting.`n`n"
    $text += "Ask the people responsible for the rollout, and note the answers:`n"
    $text += "`n"
    $text += "- Who owns Copilot and AI use (a named person or group), and who decides on new agents, connectors and data sources.`n"
    $text += "- Whether there is a written policy on acceptable use that staff have been told about.`n"
    $text += "- How often licences, usage, oversharing findings and agent inventory are reviewed, and by whom.`n"
    $text += "- Who handles an incident that involves Copilot or an agent.`n"
    $text += "`n"
    $text += 'Keep the answers, with names and dates, with the assessment records.'
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
