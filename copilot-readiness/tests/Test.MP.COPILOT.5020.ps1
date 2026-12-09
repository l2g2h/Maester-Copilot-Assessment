function Test-CopilotReadinessAgentHardCodedCredential {
    <#
    .SYNOPSIS
    Copilot Studio agents hold no credentials in their topics. Runs Maester's test MT.1119.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5020',
        Title = 'Agents have no hard-coded credentials in topics.',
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

    # Maester already checks this for Copilot Studio agents. MT.1119 skips only when it could not read the agents
    # from Dataverse, so a skip is reported as could not run.
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1119' -SkipMeansCouldNotRun
}
