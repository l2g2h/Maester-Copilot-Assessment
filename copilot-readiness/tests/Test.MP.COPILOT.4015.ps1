function Test-CopilotReadinessDlpForCopilot {
    <#
    .SYNOPSIS
    A data loss prevention policy covers the Microsoft 365 Copilot location. Runs Maester's test MT.1175.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4015',
        Title = 'A data loss prevention policy covers Microsoft 365 Copilot.',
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
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1175'
}
