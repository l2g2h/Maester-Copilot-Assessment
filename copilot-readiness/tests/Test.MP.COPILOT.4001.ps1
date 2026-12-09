function Test-CopilotReadinessUniquePermission {
    <#
    .SYNOPSIS
    Few SharePoint sites hold items with permissions of their own.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4001',
        Title = 'SharePoint sites with uniquely permissioned items.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Oversharing',
        Area = 'Data security and governance',
        ResourceType = 'Site',
        Severity = 'High',
        Tag = 'Evidence',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Largest share of sites, in percent, that hold items with unique permissions at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMaximum = 10,

        # Largest share of sites, in percent, that hold items with unique permissions at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMaximum = 30
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'SitePermissionsSharePoint'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The report ($($evidence.File)) has no rows, so there is nothing to measure."
            return $null
        }
        $found = @($rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Items with unique permissions count' -As Number) -gt 0 })
        $value = [math]::Round(100.0 * $found.Count / $rows.Count, 1)
        $finding = "$($found.Count) of $($rows.Count) SharePoint sites in the report ($value%) hold items with permissions of their own."
        $band = Get-CopilotReadinessBand -Value $value -PassMark $PassMaximum -InvestigateMark $InvestigateMaximum
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }
        $passText = if ($PassMaximum -eq 0) { 'none' } else { "$PassMaximum% or less" }
        $text += " Marks: passed at $passText, failed above $InvestigateMaximum%."
        if ($found.Count) {
            $text += "`n`nHighest (first 20):`n`n| Site | Items with unique permissions |`n| --- | --- |`n"
            foreach ($row in ($found | Sort-Object { [double](Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Items with unique permissions count' -As Number) } -Descending | Select-Object -First 20)) {
                $text += "| $(Get-CopilotReadinessEvidenceValue -Row $row -Name 'Site URL') | $(Get-CopilotReadinessEvidenceValue -Row $row -Name 'Items with unique permissions count') |`n"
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
