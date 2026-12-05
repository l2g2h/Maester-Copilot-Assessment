function Test-CopilotReadinessRetentionForCopilot {
    <#
    .SYNOPSIS
    A retention policy covers Copilot interactions. Runs Maester's test MT.1176.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4019',
        Title = 'A retention policy covers Copilot interactions.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Data lifecycle',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1176'
}
