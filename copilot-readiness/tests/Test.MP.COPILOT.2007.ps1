function Test-CopilotReadinessNoPermanentAdmins {
    <#
    .SYNOPSIS
    Highly privileged roles are not held permanently. Runs Maester's test CISA.MS.AAD.7.4.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2007',
        Title = 'Highly privileged roles are not held permanently.',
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
    return Invoke-CopilotReadinessBuiltInTest -Id 'CISA.MS.AAD.7.4'
}
