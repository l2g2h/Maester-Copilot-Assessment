function Test-CopilotReadinessAgentMakerAuthentication {
    <#
    .SYNOPSIS
    Copilot Studio agents do not use their maker's sign-in for connections. Runs Maester's test MT.1118.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5019',
        Title = 'Agents do not use the maker''s authentication for connections.',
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

    # Maester already checks this for Copilot Studio agents. MT.1118 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1118' -SkipMeansCouldNotRun
}
