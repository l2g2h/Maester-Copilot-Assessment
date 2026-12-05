function Test-CopilotReadinessLegacyAuthBlocked {
    <#
    .SYNOPSIS
    Legacy authentication is blocked. Runs Maester's test CISA.MS.AAD.1.1.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2002',
        Title = 'Legacy authentication is blocked.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Conditional Access',
        Area = 'Identity and access',
        ResourceType = 'Tenant',
        Severity = 'High',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'CISA.MS.AAD.1.1'
}
