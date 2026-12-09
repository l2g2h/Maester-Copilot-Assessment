function Test-CopilotReadinessAgentInstruction {
    <#
    .SYNOPSIS
    Copilot Studio agents with generative orchestration have custom instructions. Runs Maester's test MT.1121.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5022',
        Title = 'Agents with generative orchestration have custom instructions.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Agents',
        Area = 'Copilot administration and agents',
        ResourceType = 'Agent',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this for Copilot Studio agents. MT.1121 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1121' -SkipMeansCouldNotRun
}
