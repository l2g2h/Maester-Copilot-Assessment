function Test-CopilotReadinessLicensedUserChannel {
    <#
    .SYNOPSIS
    Copilot licensed users run Microsoft 365 Apps on an update channel that can receive Copilot.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.3001',
        Title = 'Copilot licensed users are on an eligible Microsoft 365 Apps update channel.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Microsoft 365 Apps',
        Area = 'Device, app, and network readiness',
        ResourceType = 'User',
        Severity = 'High',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Share of licensed users that must be on an eligible channel for the test to pass. The pack's own convention, not a Microsoft limit.
        [ValidateRange(1, 100)]
        [int] $MinimumEligiblePercent = 95
    )

    $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotReadiness'
    if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }

    $licensed = @($evidence.Rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^hascopilotlicen[sc]e(been)?assigned$' -As Flag) -eq $true })
    if ($licensed.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The readiness report ($($evidence.File)) shows no user with a Copilot licence."
        return $null
    }
    $notEligible = @($licensed | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Uses eligible update channel' -As Flag) -ne $true })
    $percent = [math]::Round(100.0 * ($licensed.Count - $notEligible.Count) / $licensed.Count, 1)
    $passed = $percent -ge $MinimumEligiblePercent

    $text = if ($passed) { "Well done. $percent% of Copilot licensed users are on an eligible update channel ($($licensed.Count - $notEligible.Count) of $($licensed.Count))." }
    else { "Only $percent% of Copilot licensed users are on an eligible update channel ($($licensed.Count - $notEligible.Count) of $($licensed.Count)). The pass mark is $MinimumEligiblePercent%." }
    if ($notEligible.Count) {
        $text += "`n`nLicensed users not shown as on an eligible channel (first 20):`n`n| User |`n| --- |`n"
        foreach ($row in ($notEligible | Select-Object -First 20)) { $text += "| $(Get-CopilotReadinessEvidenceValue -Row $row -Pattern '^(userprincipalname|username)$') |`n" }
    }
    $text += "`n`nSource: $($evidence.File), $(@($evidence.Rows).Count) rows."
    if ($evidence.Note) { $text += " $($evidence.Note)" }
    Add-MtTestResultDetail -Result $text
    return $passed
}
