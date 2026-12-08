function Test-CopilotReadinessAgentBroadSharing {
    <#
    .SYNOPSIS
    Copilot Studio agents are not shared with everyone. Runs Maester's test MT.1113.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5015',
        Title = 'Agents are not shared with unrestricted access.',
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

    # Maester already checks this for Copilot Studio agents. MT.1113 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1113' -SkipMeansCouldNotRun
}
