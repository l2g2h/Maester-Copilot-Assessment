function Test-CopilotReadinessExternalSharing {
    <#
    .SYNOPSIS
    External sharing of SharePoint and OneDrive is limited. Runs Maester's tests CISA.MS.SHAREPOINT.1.1, CISA.MS.SHAREPOINT.1.2.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4008',
        Title = 'External sharing of SharePoint and OneDrive is limited.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'SharePoint sharing',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'High',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'CISA.MS.SHAREPOINT.1.1', 'CISA.MS.SHAREPOINT.1.2'
}
