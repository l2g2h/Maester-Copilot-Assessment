function Test-CopilotReadinessGlobalAdminCount {
    <#
    .SYNOPSIS
    The number of Global Administrators is small. Runs Maester's test CISA.MS.AAD.7.1.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2003',
        Title = 'The number of Global Administrators is small.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Privileged roles',
        Area = 'Identity and access',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'CISA.MS.AAD.7.1'
}
