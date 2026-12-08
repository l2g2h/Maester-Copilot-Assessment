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
        # Largest share of licensed users with no Copilot activity at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMaximumPercent = 2,

        # Largest share of licensed users with no Copilot activity at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMaximumPercent = 10
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotUsage'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The usage report ($($evidence.File)) has no rows, so there is nothing to measure."
            return $null
        }

        $unused = @($rows | Where-Object { -not (Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^lastactivitydate(utc)?$' -As Date) })
        $percent = [math]::Round(100.0 * $unused.Count / $rows.Count, 1)
        $band = Get-CopilotReadinessBand -Value $percent -PassMark $PassMaximumPercent -InvestigateMark $InvestigateMaximumPercent

        $text = switch ($band) {
            'Passed' { "Well done. $($unused.Count) of $($rows.Count) Copilot licensed users ($percent%) show no Copilot activity in the report. Marks: passed at $PassMaximumPercent% or less, failed above $InvestigateMaximumPercent%." }
            'Investigate' { "To look into. $($unused.Count) of $($rows.Count) Copilot licensed users ($percent%) show no Copilot activity in the report. Marks: passed at $PassMaximumPercent% or less, failed above $InvestigateMaximumPercent%." }
            default { "$($unused.Count) of $($rows.Count) Copilot licensed users ($percent%) show no Copilot activity in the report. Marks: passed at $PassMaximumPercent% or less, failed above $InvestigateMaximumPercent%." }
        }
        if ($unused.Count) {
            $text += "`n`nUsers with no activity (first 20):`n`n| User |`n| --- |`n"
            foreach ($row in ($unused | Select-Object -First 20)) { $text += "| $(Get-CopilotReadinessEvidenceValue -Row $row -Pattern '^(userprincipalname|username)$') |`n" }
        }
        $text += "`n`nSource: $($evidence.File), $($rows.Count) rows."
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
