function Test-CopilotReadinessUnusedLicence {
    <#
    .SYNOPSIS
    Few Copilot licensed users show no Copilot activity at all in the usage report.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1002',
        Title = 'Copilot licences are in use.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Licensing',
        Area = 'Licensing and prerequisites',
        ResourceType = 'User',
        Severity = 'Medium',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Largest share of licensed users with no Copilot activity for the test to pass. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $MaximumUnusedPercent = 20
    )

    $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotUsage'
    if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
    $rows = @($evidence.Rows)
    if ($rows.Count -eq 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The usage report ($($evidence.File)) has no rows, so there is nothing to measure."
        return $null
    }

    $unused = @($rows | Where-Object { -not (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^lastactivitydate(utc)?$' -As Date) })
    $percent = [math]::Round(100.0 * $unused.Count / $rows.Count, 1)
    $passed = $percent -le $MaximumUnusedPercent

    $text = if ($passed) { "Well done. $($unused.Count) of $($rows.Count) Copilot licensed users ($percent%) show no Copilot activity in the report. The pass mark is $MaximumUnusedPercent% or less." }
    else { "$($unused.Count) of $($rows.Count) Copilot licensed users ($percent%) show no Copilot activity in the report. The pass mark is $MaximumUnusedPercent% or less." }
    if ($unused.Count) {
        $text += "`n`nUsers with no activity (first 20):`n`n| User |`n| --- |`n"
        foreach ($row in ($unused | Select-Object -First 20)) { $text += "| $(Get-CopilotReadinessEvidenceValue -Row $row -Pattern '^(userprincipalname|username)$') |`n" }
    }
    $text += "`n`nSource: $($evidence.File), $($rows.Count) rows."
    if ($evidence.Note) { $text += " $($evidence.Note)" }
    Add-MtTestResultDetail -Result $text
    return $passed
}
