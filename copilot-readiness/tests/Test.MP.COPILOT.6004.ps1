function Test-CopilotReadinessAuthoringUse {
    <#
    .SYNOPSIS
    Copilot is used in Word, Excel or PowerPoint, not only in chat.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.6004',
        Title = 'Copilot is used in Word, Excel or PowerPoint.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Adoption',
        Area = 'Adoption and operating model',
        ResourceType = 'User',
        Severity = 'Low',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Share of the users with any Copilot activity who also used it in Word, Excel or PowerPoint at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMinimumPercent = 40,

        # Share of the users with any Copilot activity who also used it in Word, Excel or PowerPoint at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMinimumPercent = 20
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotUsage'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)

        # The per-app columns are worded differently in the portal export ("Last activity date of Word Copilot (UTC)")
        # and in the Graph report ("Word Copilot Last Activity Date"), so they are found by what they contain.
        $appPatterns = @{
            Word       = '^(?=.*word)(?=.*lastactivitydate)'
            Excel      = '^(?=.*excel)(?=.*lastactivitydate)'
            PowerPoint = '^(?=.*powerpoint)(?=.*lastactivitydate)'
        }
        $keys = if ($rows.Count) { @($rows[0].PSObject.Properties.Name | ForEach-Object { ConvertTo-CopilotReadinessColumnKey $_ }) } else { @() }
        $present = @($appPatterns.Keys | Where-Object { $pattern = $appPatterns[$_]; $keys | Where-Object { $_ -match $pattern } })
        if ($present.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The usage report ($($evidence.File)) has no rows or no last-activity columns for Word, Excel or PowerPoint."
            return $null
        }

        $active = @($rows | Where-Object { Get-CopilotReadinessEvidenceValue -Row $_ -Pattern '^lastactivitydate(utc)?$' -As Date })
        if ($active.Count -eq 0) {
            Add-MtTestResultDetail -Result "None of the $($rows.Count) Copilot licensed users in the report shows any Copilot activity.`n`nSource: $($evidence.File), $($rows.Count) rows."
            return $false
        }
        $authoring = @($active | Where-Object {
                $row = $_
                $present | Where-Object { Get-CopilotReadinessEvidenceValue -Row $row -Pattern $appPatterns[$_] -As Date }
            }).Count
        $percent = [math]::Round(100.0 * $authoring / $active.Count, 1)
        $band = Get-CopilotReadinessBand -Value $percent -PassMark $PassMinimumPercent -InvestigateMark $InvestigateMinimumPercent -HigherIsBetter

        $text = switch ($band) {
            'Passed' { "Well done. $percent% of the users with Copilot activity have used it in Word, Excel or PowerPoint ($authoring of $($active.Count)). Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
            'Investigate' { "To look into. $percent% of the users with Copilot activity have used it in Word, Excel or PowerPoint ($authoring of $($active.Count)). Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
            default { "$percent% of the users with Copilot activity have used it in Word, Excel or PowerPoint ($authoring of $($active.Count)). Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%." }
        }
        $text += "`n`nSource: $($evidence.File), $($rows.Count) rows. Apps found in the file: $(($present | Sort-Object) -join ', ')."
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
