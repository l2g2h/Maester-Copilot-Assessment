function Test-CopilotReadinessDeviceChannel {
    <#
    .SYNOPSIS
    Devices run Microsoft 365 Apps on an update channel that can receive Copilot, according to the Apps inventory.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.3003',
        Title = 'Devices are on an eligible Microsoft 365 Apps update channel (inventory).',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Microsoft 365 Apps',
        Area = 'Device, app, and network readiness',
        ResourceType = 'Device',
        Severity = 'Medium',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Share of devices on an eligible channel at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMinimumPercent = 95,

        # Share of devices on an eligible channel at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMinimumPercent = 80
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'AppsInventory'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The inventory ($($evidence.File)) has no rows, so there is nothing to measure."
            return $null
        }

        # Microsoft's readiness report counts Current Channel and Monthly Enterprise Channel as eligible; only those two names are counted here.
        $channels = $rows | Group-Object { ([string](Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Update channel')).Trim() } | Sort-Object Count -Descending
        $eligible = [int](($channels | Where-Object { $_.Name -in 'Current Channel', 'Monthly Enterprise Channel' } | Measure-Object Count -Sum).Sum)
        $percent = [math]::Round(100.0 * $eligible / $rows.Count, 1)
        $band = Get-CopilotReadinessBand -Value $percent -PassMark $PassMinimumPercent -InvestigateMark $InvestigateMinimumPercent -HigherIsBetter

        $finding = "$percent% of the devices in the inventory are on Current Channel or Monthly Enterprise Channel ($eligible of $($rows.Count))."
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }
        $text += " Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%."
        $text += "`n`n| Update channel in the inventory | Devices | Eligible per Microsoft |`n| --- | --- | --- |`n"
        foreach ($channel in $channels) {
            $eligibleText = if ($channel.Name -in 'Current Channel', 'Monthly Enterprise Channel') { 'Yes' } else { 'Not named as eligible by Microsoft' }
            $text += "| $(if ($channel.Name) { $channel.Name } else { '(empty)' }) | $($channel.Count) | $eligibleText |`n"
        }
        $text += "`n`nMicrosoft names Current Channel and Monthly Enterprise Channel as eligible in its [Copilot readiness report](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness) (checked 2026-12-07). Preview channels and others are listed above and not counted. Microsoft changes this from time to time, so check that page before acting on the devices marked not eligible."
        $text += "`n`nThis counts devices, not users. Source: $($evidence.File), $($rows.Count) rows."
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
