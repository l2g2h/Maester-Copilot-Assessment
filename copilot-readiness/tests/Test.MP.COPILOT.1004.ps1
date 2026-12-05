function Test-CopilotReadinessLicenceCountAgreement {
    <#
    .SYNOPSIS
    The number of Copilot licensed users in the directory agrees with Microsoft's readiness report.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1004',
        Title = 'The readiness report agrees with the directory on who holds a Copilot licence.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Licensing',
        Area = 'Licensing and prerequisites',
        ResourceType = 'User',
        Severity = 'Low',
        Tag = 'Evidence',
        Service = 'Graph'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Largest difference between the two counts, as a share of the directory count, that still passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $MaximumDifferencePercent = 5
    )

    $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotReadiness'
    if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }

    $directory = @(Get-CopilotReadinessLicensedUser).Count
    $report = @($evidence.Rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^hascopilotlicen[sc]e(been)?assigned$' -As Flag) -eq $true }).Count
    if ($directory -eq 0 -and $report -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Neither the directory nor the readiness report shows a user with a Copilot licence.'
        return $null
    }

    $difference = [math]::Abs($directory - $report)
    $percent = if ($directory -gt 0) { [math]::Round(100.0 * $difference / $directory, 1) } else { 100 }
    $source = "`n`nSource: $($evidence.File), $(@($evidence.Rows).Count) rows, and Microsoft Graph."
    if ($percent -le $MaximumDifferencePercent) {
        Add-MtTestResultDetail -Result "Well done. The directory shows $directory users with a Copilot licence and the readiness report shows $report.$source"
        return $true
    }
    $text = "To look into. The directory shows $directory users with a Copilot licence and the readiness report shows $report, a difference of $percent% (the pass mark is $MaximumDifferencePercent% or less). "
    $text += "The report is refreshed some days behind the directory, so a recent licence change is the usual cause. Export the report again; if the difference stays, the figures taken from the report in this assessment describe a different set of users.$source"
    Add-MtTestResultDetail -Investigate -Result $text
    return $false
}
