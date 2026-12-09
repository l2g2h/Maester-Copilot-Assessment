function Test-CopilotReadinessLicenceCountAgreement {
    <#
    .SYNOPSIS
    Shows the number of Copilot licensed users in the directory beside the number in Microsoft's readiness report. For information.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1004',
        Title = 'Copilot licence count in the directory and in the readiness report.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Licensing',
        Area = 'Licensing and prerequisites',
        ResourceType = 'User',
        Severity = 'Info',
        Tag = ('Information', 'Evidence'),
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }

        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotReadiness'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }

        $directory = @(Get-CopilotReadinessLicensedUser).Count
        $report = @($evidence.Rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^hascopilotlicen[sc]e(been)?assigned$' -As Flag) -eq $true }).Count
        if ($directory -eq 0 -and $report -eq 0) {
            Write-CopilotReadinessLicenceMissing -Kind Copilot -Detail 'Neither the directory nor the readiness report shows a user with a Copilot licence, so there are no counts to compare.'
            return $false
        }

        $text = "For information. The directory shows $directory users with a Copilot licence and the readiness report shows $report (a difference of $([math]::Abs($directory - $report))). "
        $text += "The report is refreshed some days behind the directory. Where the two differ by more than recent licence changes explain, the figures this assessment takes from the report describe a different set of users."
        $text += "`n`nSource: $($evidence.File), $(@($evidence.Rows).Count) rows, and Microsoft Graph."
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
