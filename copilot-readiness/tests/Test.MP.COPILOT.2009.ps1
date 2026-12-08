function Test-CopilotReadinessRiskyLicensedUser {
    <#
    .SYNOPSIS
    No user who holds a Microsoft 365 Copilot licence is currently flagged as at risk by Microsoft Entra ID Protection.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.2009',
        Title = 'No Copilot licensed user is flagged as at risk.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'ID Protection',
        Area = 'Identity and access',
        ResourceType = 'User',
        Severity = 'High',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }
        # Risky-user data comes from Microsoft Entra ID Protection, which needs Microsoft Entra ID P2.
        if ((Get-MtLicenseInformation -Product EntraID) -notin 'P2', 'Governance') {
            Write-CopilotReadinessLicenceMissing -Kind Security -Detail 'The tenant has no Microsoft Entra ID P2 licence, so Microsoft Entra ID Protection keeps no list of risky users to compare with the Copilot licence holders.'
            return $false
        }

        $licensed = @(Get-CopilotReadinessLicensedUser)
        if ($licensed.Count -eq 0) {
            Write-CopilotReadinessLicenceMissing -Kind Copilot -Detail 'No user holds a licence that includes Microsoft 365 Copilot, so there is nobody to compare with the risky users list.'
            return $false
        }

        $risky = @(Invoke-MtGraphRequest -RelativeUri 'identityProtection/riskyUsers' -Filter "riskState eq 'atRisk'" -Select 'id', 'riskLevel', 'riskLastUpdatedDateTime')
        $riskById = @{}
        foreach ($entry in $risky) { $riskById[$entry.id] = $entry }

        $hits = @($licensed | Where-Object { $riskById.ContainsKey($_.id) })
        if ($hits.Count -eq 0) {
            Add-MtTestResultDetail -Result "Well done. None of the $($licensed.Count) users with a Microsoft 365 Copilot licence is currently flagged as at risk."
            return $true
        }

        $rows = foreach ($user in ($hits | Sort-Object displayName)) {
            $entry = $riskById[$user.id]
            "| $($user.displayName) | $($entry.riskLevel) | $($entry.riskLastUpdatedDateTime) |"
        }
        $text = "$($hits.Count) of the $($licensed.Count) users with a Microsoft 365 Copilot licence are currently flagged as at risk.`n`n"
        $text += "| User | Risk level | Risk last updated |`n| --- | --- | --- |`n" + ($rows -join "`n")
        Add-MtTestResultDetail -Result $text
        return $false
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
