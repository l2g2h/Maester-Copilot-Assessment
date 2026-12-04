function Test-CopilotReadinessMfaCapableUsers {
    <#
    .SYNOPSIS
    All member users are registered for multifactor authentication. Runs Maester's test CIS.M365.5.2.3.4.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2006',
        Title = 'All member users are registered for multifactor authentication.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Authentication methods',
        Area = 'Identity and access',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'CIS.M365.5.2.3.4'
}
