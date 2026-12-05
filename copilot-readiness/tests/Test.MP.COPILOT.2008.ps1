function Test-CopilotReadinessGuestAndConsentSettings {
    <#
    .SYNOPSIS
    Guest access, guest invitations and user consent to apps are restricted. Runs Maester's tests CISA.MS.AAD.8.1, CISA.MS.AAD.8.2, CISA.MS.AAD.5.2.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2008',
        Title = 'Guest access, guest invitations and user consent to apps are restricted.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'External collaboration',
        Area = 'Identity and access',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. The engine decides whether its tests can run (connections, licences).
    return Invoke-CopilotReadinessBuiltInTest -Id 'CISA.MS.AAD.8.1', 'CISA.MS.AAD.8.2', 'CISA.MS.AAD.5.2'
}
