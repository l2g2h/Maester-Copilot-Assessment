function Test-CopilotReadinessAgentOwner {
    <#
    .SYNOPSIS
    Copilot Studio agents have an active owner. Runs Maester's test MT.1122.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5003',
        Title = 'Agents have an active owner.',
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

    # Maester already checks this for Copilot Studio agents. MT.1122 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1122' -SkipMeansCouldNotRun
}
