function Test-CopilotReadinessLicensedUserMailbox {
    <#
    .SYNOPSIS
    Every user with a Microsoft 365 Copilot licence has a mailbox in Exchange Online.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1006',
        Title = 'Copilot licensed users have an Exchange Online mailbox.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Licensing',
        Area = 'Licensing and prerequisites',
        ResourceType = 'User',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph', 'ExchangeOnline')) { return $false }

        $licensed = @(Get-CopilotReadinessLicensedUser | Where-Object { $_.accountEnabled })
        if ($licensed.Count -eq 0) {
            Write-CopilotReadinessLicenceMissing -Kind Copilot -Detail 'No enabled user holds a licence that includes Microsoft 365 Copilot, so there is nobody whose mailbox could be checked.'
            return $false
        }

        $mailboxNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        foreach ($mailbox in @(Get-MtExo -Request EXOMailbox)) {
            if ($mailbox.UserPrincipalName) { [void]$mailboxNames.Add([string]$mailbox.UserPrincipalName) }
        }

        $missing = @($licensed | Where-Object { -not $mailboxNames.Contains([string]$_.userPrincipalName) })
        if ($missing.Count -eq 0) {
            Add-MtTestResultDetail -Result "Well done. All $($licensed.Count) enabled users with a Microsoft 365 Copilot licence have a mailbox in Exchange Online."
            return $true
        }

        $rows = foreach ($user in ($missing | Sort-Object displayName)) { "| $($user.displayName) | $($user.userPrincipalName) |" }
        $text = "$($missing.Count) of the $($licensed.Count) enabled users with a Microsoft 365 Copilot licence have no mailbox in Exchange Online. Their mailbox may be on an Exchange server on-premises, or they may have no Exchange licence.`n`n"
        $text += "| User | Sign-in name |`n| --- | --- |`n" + ($rows -join "`n")
        Add-MtTestResultDetail -Investigate -Result $text
        return $false
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
