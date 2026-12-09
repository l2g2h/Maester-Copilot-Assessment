function Test-CopilotReadinessOneDriveAnyoneLink {
    <#
    .SYNOPSIS
    OneDrive accounts hold few "Anyone" links.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4007',
        Title = '"Anyone" links in OneDrive.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Oversharing',
        Area = 'Data security and governance',
        ResourceType = 'Site',
        Severity = 'Low',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Largest number of "Anyone" links across all OneDrive accounts at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100000000)]
        [int] $PassMaximum = 0,

        # Largest number of "Anyone" links across all OneDrive accounts at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100000000)]
        [int] $InvestigateMaximum = 500
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'SitePermissionsOneDrive'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The report ($($evidence.File)) has no rows, so there is nothing to measure."
            return $null
        }
        $found = @($rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Anyone link count' -As Number) -gt 0 })
        $value = [double](($found | ForEach-Object { Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Anyone link count' -As Number } | Measure-Object -Sum).Sum)
        $finding = "The report counts $value 'Anyone' links in $($found.Count) of $($rows.Count) OneDrive accounts."
        $band = Get-CopilotReadinessBand -Value $value -PassMark $PassMaximum -InvestigateMark $InvestigateMaximum
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }
        $passText = if ($PassMaximum -eq 0) { 'none' } else { "$PassMaximum or less" }
        $text += " Marks: passed at $passText, failed above $InvestigateMaximum."
        if ($found.Count) {
            $text += "`n`nHighest (first 20):`n`n| Site | Anyone links |`n| --- | --- |`n"
            foreach ($row in ($found | Sort-Object { [double](Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Anyone link count' -As Number) } -Descending | Select-Object -First 20)) {
                $text += "| $(Get-CopilotReadinessEvidenceValue -Row $row -Name 'Site URL') | $(Get-CopilotReadinessEvidenceValue -Row $row -Name 'Anyone link count') |`n"
            }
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
