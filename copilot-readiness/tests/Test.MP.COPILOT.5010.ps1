function Test-CopilotReadinessAgentAuthentication {
    <#
    .SYNOPSIS
    Copilot Studio agents require users to sign in. Runs Maester's test MT.1114.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5010',
        Title = 'Agents require users to sign in.',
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

    # Maester already checks this for Copilot Studio agents. MT.1114 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1114' -SkipMeansCouldNotRun
}
