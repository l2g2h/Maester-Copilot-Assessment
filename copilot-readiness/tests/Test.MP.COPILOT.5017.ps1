function Test-CopilotReadinessAgentEmailInput {
    <#
    .SYNOPSIS
    Copilot Studio agents do not send email whose content the AI controls. Runs Maester's test MT.1116.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5017',
        Title = 'Agents do not send email with AI-controlled inputs.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Agents',
        Area = 'Copilot administration and agents',
        ResourceType = 'Agent',
        Severity = 'High',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this for Copilot Studio agents. MT.1116 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1116' -SkipMeansCouldNotRun
}
