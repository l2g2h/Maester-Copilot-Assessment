function Test-CopilotReadinessMfaForEveryUser {
    <#
    .SYNOPSIS
    Multifactor authentication is required for all users. Runs Maester's test MT.1007.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2001',
        Title = 'Multifactor authentication is required for all users.',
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
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1007'
}
