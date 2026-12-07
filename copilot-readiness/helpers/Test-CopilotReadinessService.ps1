function Test-CopilotReadinessService {
    <#
    .SYNOPSIS
    Checks that the services a test reads are connected; when one is not, records an Investigate result that says so.

    .DESCRIPTION
    This pack's rule: a test that could not run is an open item, not a skipped one. A test therefore
    declares Service = 'None', so Maester starts it whatever is connected, and calls this helper
    first. When every named service is connected the helper returns $true and the test carries on.
    Otherwise it records Investigate, with the services that are missing and how to connect them,
    and returns $false; the test then returns $false.

    Skipped stays for a test that ran and found nothing to judge (no Copilot licence in the tenant,
    an empty report).

    .PARAMETER Service
    One or more of Graph, ExchangeOnline, SecurityCompliance, SharePointOnline: the names Test-MtConnection takes.

    .EXAMPLE
    if (-not (Test-CopilotReadinessService -Service 'Graph', 'ExchangeOnline')) { return $false }
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('Graph', 'ExchangeOnline', 'SecurityCompliance', 'SharePointOnline')]
        [string[]] $Service
    )

    $names = @{
        Graph              = 'Microsoft Graph'
        ExchangeOnline     = 'Exchange Online'
        SecurityCompliance = 'Security & Compliance'
        SharePointOnline   = 'SharePoint Online'
    }
    $missing = @($Service | Where-Object { -not (Test-MtConnection -Service $_) })
    if ($missing.Count -eq 0) { return $true }

    $text = "To verify: this test could not run. Not connected to $((@($missing | ForEach-Object { $names[$_] })) -join ' and ').`n`n"
    $text += "Run the assessment with the service included, for example ``-Service $($Service -join ', ')``"
    if ($missing -contains 'SharePointOnline') { $text += " (SharePoint Online also needs ``-SharePointClientId``)" }
    $text += ", or connect with Connect-Maester before running the pack. See [Connect-Maester](https://maester.dev/docs/commands/Connect-Maester)."
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
