function Test-CopilotReadinessWideOneDrive {
    <#
    .SYNOPSIS
    Few OneDrive accounts are reachable by many users.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4005',
        Title = 'OneDrive accounts reachable by many users.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Oversharing',
        Area = 'Data security and governance',
        ResourceType = 'Site',
        Severity = 'Medium',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # A site or account counts when at least this many users have access to it. The pack's own convention.
        [ValidateRange(1, 1000000)]
        [int] $UserCount = 100,

        # Largest share of OneDrive accounts, in percent, reachable by that many users at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMaximum = 1,

        # Largest share of OneDrive accounts, in percent, reachable by that many users at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMaximum = 5
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'SitePermissionsOneDrive'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The report ($($evidence.File)) has no rows, so there is nothing to measure."
            return $null
        }
        $found = @($rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Number of users having access' -As Number) -ge $UserCount })
        $value = [math]::Round(100.0 * $found.Count / $rows.Count, 1)
        $finding = "$($found.Count) of $($rows.Count) OneDrive accounts in the report ($value%) are reachable by $UserCount or more users."
        $band = Get-CopilotReadinessBand -Value $value -PassMark $PassMaximum -InvestigateMark $InvestigateMaximum
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }
        $passText = if ($PassMaximum -eq 0) { 'none' } else { "$PassMaximum% or less" }
        $text += " Marks: passed at $passText, failed above $InvestigateMaximum%."
        if ($found.Count) {
            $text += "`n`nHighest (first 20):`n`n| Site | Users having access |`n| --- | --- |`n"
            foreach ($row in ($found | Sort-Object { [double](Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Number of users having access' -As Number) } -Descending | Select-Object -First 20)) {
                $text += "| $(Get-CopilotReadinessEvidenceValue -Row $row -Name 'Site URL') | $(Get-CopilotReadinessEvidenceValue -Row $row -Name 'Number of users having access') |`n"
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
