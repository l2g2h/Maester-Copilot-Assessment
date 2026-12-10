function Test-CopilotReadinessBrowserCookie {
    <#
    .SYNOPSIS
    Manual check: browsers allow the third-party cookies Copilot needs.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.3004',
        Title = 'Browsers allow the third-party cookies Copilot needs.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Microsoft 365 Apps',
        Area = 'Device, app, and network readiness',
        ResourceType = 'Device',
        Severity = 'Medium',
        Tag = 'Manual',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $text = "To verify by hand. Browser policy is set on devices, which this pack does not read.`n`n"
    $text += "Check the browser policy that applies to managed devices (Microsoft Edge and Google Chrome policies in Intune or Group Policy):`n"
    $text += "`n"
    $text += "- Third-party cookies are not blocked for Word, Excel and PowerPoint for the web. Microsoft says Copilot in those apps needs them.`n"
    $text += "- ``[*.]safelinks.protection.outlook.com`` is allowed to use third-party cookies (for example in the ``CookiesAllowedForUrls`` policy). Without it, links in Copilot Chat answers show 'Unable to verify link' and do not open.`n"
    $text += "`n"
    $text += 'Keep a screenshot of the policy with the assessment records.'
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
