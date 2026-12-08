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
        # Share of licensed users on an eligible channel at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMinimumPercent = 95,

        # Share of licensed users on an eligible channel at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMinimumPercent = 80
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotReadiness'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }

        $licensed = @($evidence.Rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^hascopilotlicen[sc]e(been)?assigned$' -As Flag) -eq $true })
        if ($licensed.Count -eq 0) {
            Write-CopilotReadinessLicenceMissing -Kind Copilot -Detail "The readiness report ($($evidence.File)) shows no user with a Copilot licence, so there is nobody whose update channel could be measured."
            return $false
        }
        $notEligible = @($licensed | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Uses eligible update channel' -As Flag) -ne $true })
        $percent = [math]::Round(100.0 * ($licensed.Count - $notEligible.Count) / $licensed.Count, 1)
        $band = Get-CopilotReadinessBand -Value $percent -PassMark $PassMinimumPercent -InvestigateMark $InvestigateMinimumPercent -HigherIsBetter

        $text = switch ($band) {
            'Passed' { "Well done. $percent% of Copilot licensed users are on an eligible update channel ($($licensed.Count - $notEligible.Count) of $($licensed.Count)). Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
            'Investigate' { "To look into. $percent% of Copilot licensed users are on an eligible update channel ($($licensed.Count - $notEligible.Count) of $($licensed.Count)). Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
            default { "$percent% of Copilot licensed users are on an eligible update channel ($($licensed.Count - $notEligible.Count) of $($licensed.Count)). Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
        }
        if ($notEligible.Count) {
            $text += "`n`nLicensed users not shown as on an eligible channel (first 20):`n`n| User |`n| --- |`n"
            foreach ($row in ($notEligible | Select-Object -First 20)) { $text += "| $(Get-CopilotReadinessEvidenceValue -Row $row -Pattern '^(userprincipalname|username)$') |`n" }
        }
        $text += "`n`nSource: $($evidence.File), $(@($evidence.Rows).Count) rows."
        if ($evidence.Note) { $text += " $($evidence.Note)" }
        if ($band -eq 'Investigate') {
            Add-MtTestResultDetail -Investigate -Result $text
            return $false
        }
        Add-MtTestResultDetail -Result $text
        return ($band -eq 'Passed')
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
