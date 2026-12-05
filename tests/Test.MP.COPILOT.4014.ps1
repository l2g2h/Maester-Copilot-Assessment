function Test-CopilotReadinessDlpEnabled {
    <#
    .SYNOPSIS
    Data loss prevention policies are enabled. Runs Maester's test CIS.M365.3.2.1.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4014',
        Title = 'Data loss prevention policies are enabled.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Data loss prevention',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'CIS.M365.3.2.1'
}
