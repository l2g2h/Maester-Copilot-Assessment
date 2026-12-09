function Test-CopilotReadinessAgentMcpTool {
    <#
    .SYNOPSIS
    Copilot Studio agents use MCP server tools only after review. Runs Maester's test MT.1120.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5021',
        Title = 'Agents do not use MCP server tools without review.',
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

    # Maester already checks this for Copilot Studio agents. MT.1120 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1120' -SkipMeansCouldNotRun
}
