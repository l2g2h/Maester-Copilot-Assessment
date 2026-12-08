function Test-CopilotReadinessAgentHttpRequest {
    <#
    .SYNOPSIS
    Copilot Studio agents make no risky HTTP requests. Runs Maester's test MT.1115.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5016',
        Title = 'Agents have no risky HTTP configurations.',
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

    # Maester already checks this for Copilot Studio agents. MT.1115 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1115' -SkipMeansCouldNotRun
}
