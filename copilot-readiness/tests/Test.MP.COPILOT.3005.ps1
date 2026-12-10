function Test-CopilotReadinessNetwork {
    <#
    .SYNOPSIS
    Manual check: the network allows Copilot traffic, including WebSockets.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.3005',
        Title = 'The network allows Copilot traffic, including WebSockets.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Network',
        Area = 'Device, app, and network readiness',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Tag = 'Manual',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $text = "To verify by hand. Network paths can only be tested from the places people work, not from this assessment.`n`n"
    $text += "From a device on each kind of network people use (office, VPN, home):`n"
    $text += "`n"
    $text += "1. Open Microsoft's connectivity test for Copilot, https://connectivity.m365.cloud.microsoft/copilot , and run it.`n"
    $text += "2. Note whether HTTP connectivity and the WebSocket connection pass, and the latency it reports.`n"
    $text += "`n"
    $text += "Ask the team that manages proxies, firewalls and secure web gateways whether ``*.cloud.microsoft`` and ``*.office.com`` are allowed and whether WebSocket (WSS) connections to them are inspected or blocked.`n"
    $text += "`n"
    $text += 'Keep the test report of each network with the assessment records.'
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
