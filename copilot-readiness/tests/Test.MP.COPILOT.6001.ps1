function Test-CopilotReadinessActiveUser {
    <#
    .SYNOPSIS
    Most Copilot licensed users were active in Copilot recently.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.6001',
        Title = 'Copilot licensed users are active.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Adoption',
        Area = 'Adoption and operating model',
        ResourceType = 'User',
        Severity = 'Medium',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # A user counts as active when their last Copilot activity is within this many days of the report's date.
        [ValidateRange(1, 180)]
        [int] $ActiveDays = 30,

        # Share of licensed users that must be active for the test to pass. The pack's own convention, not a Microsoft limit.
        [ValidateRange(1, 100)]
        [int] $MinimumActivePercent = 50
    )

    $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotUsage'
    if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
    $rows = @($evidence.Rows)
    if ($rows.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The usage report ($($evidence.File)) has no rows, so there is nothing to measure."
        return $null
    }

    # The report's own date is the reference, so an older export is measured as of the day it describes.
    $reportDate = $rows | ForEach-Object { Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Report Refresh Date' -As Date } | Where-Object { $_ } | Sort-Object -Descending | Select-Object -First 1
    $dateNote = "as of the report's date, $('{0:yyyy-MM-dd}' -f $reportDate)"
    if (-not $reportDate) {
        $reportDate = $rows | ForEach-Object { Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^lastactivitydate(utc)?$' -As Date } | Where-Object { $_ } | Sort-Object -Descending | Select-Object -First 1
        $dateNote = "as of the newest activity in the file, $('{0:yyyy-MM-dd}' -f $reportDate), because the file has no report date"
    }
    if (-not $reportDate) {
        Add-MtTestResultDetail -Result "None of the $($rows.Count) Copilot licensed users in the report has a last activity date.`n`nSource: $($evidence.File), $($rows.Count) rows."
        return $false
    }

    $cutoff = $reportDate.AddDays(-$ActiveDays)
    $active = @($rows | Where-Object { $last = Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^lastactivitydate(utc)?$' -As Date; $last -and $last -ge $cutoff }).Count
    $percent = [math]::Round(100.0 * $active / $rows.Count, 1)
    $passed = $percent -ge $MinimumActivePercent

    $text = if ($passed) { "Well done. $percent% of Copilot licensed users were active in the last $ActiveDays days ($active of $($rows.Count)), $dateNote." }
    else { "Only $percent% of Copilot licensed users were active in the last $ActiveDays days ($active of $($rows.Count)), $dateNote. The pass mark is $MinimumActivePercent%." }
    $text += "`n`nSource: $($evidence.File), $($rows.Count) rows."
    if ($evidence.Note) { $text += " $($evidence.Note)" }
    Add-MtTestResultDetail -Result $text
    return $passed
}
