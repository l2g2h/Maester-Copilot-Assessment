function Test-CopilotReadinessDefaultSharingLink {
    <#
    .SYNOPSIS
    The default sharing link is for specific people. Runs Maester's test CISA.MS.SHAREPOINT.2.1.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4009',
        Title = 'The default sharing link is for specific people.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'SharePoint sharing',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'CISA.MS.SHAREPOINT.2.1'
}
