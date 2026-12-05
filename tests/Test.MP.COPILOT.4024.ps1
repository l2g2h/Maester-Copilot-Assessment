function Test-CopilotReadinessInsiderRiskForAi {
    <#
    .SYNOPSIS
    An Insider Risk Management policy for risky AI use is enabled. Runs Maester's test MT.1174.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4024',
        Title = 'An Insider Risk Management policy covers risky use of AI.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Insider Risk Management',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether MT.1174 can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1174'
}
