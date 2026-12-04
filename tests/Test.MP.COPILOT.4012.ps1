function Test-CopilotReadinessLabelsPublished {
    <#
    .SYNOPSIS
    Sensitivity labels are published. Runs Maester's tests MT.1173, CIS.M365.3.3.1.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4012',
        Title = 'Sensitivity labels are published.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Sensitivity labels',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'High',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1173', 'CIS.M365.3.3.1'
}
