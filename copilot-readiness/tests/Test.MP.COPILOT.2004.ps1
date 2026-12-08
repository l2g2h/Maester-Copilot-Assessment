function Test-CopilotReadinessGuestCount {
    <#
    .SYNOPSIS
    Counts the guest accounts in the directory. For information.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2004',
        Title = 'Number of guest accounts in the directory.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'External collaboration',
        Area = 'Identity and access',
        ResourceType = 'Tenant',
        Severity = 'Info',
        Tag = 'Information',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }

        $guests = @(Invoke-MtGraphRequest -RelativeUri 'users' -Filter "userType eq 'Guest'" -Select 'id', 'accountEnabled')
        $enabled = @($guests | Where-Object { $_.accountEnabled }).Count
        $disabled = $guests.Count - $enabled

        $text = "For information. The directory has **$($guests.Count)** guest accounts: $enabled enabled and $disabled disabled.`n`n"
        $text += 'Guests keep access to the sites, teams and files shared with them until someone removes it. Review guests who no longer need access before Copilot makes shared content easier to find for everyone who can reach it.'
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
