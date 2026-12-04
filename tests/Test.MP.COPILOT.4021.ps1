function Test-CopilotReadinessAuditLogOn {
    <#
    .SYNOPSIS
    The unified audit log is on. Runs Maester's test MT.1172.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4021',
        Title = 'The unified audit log is on.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Audit',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'High',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1172'
}
