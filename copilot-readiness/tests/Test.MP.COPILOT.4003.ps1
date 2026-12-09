function Test-CopilotReadinessEveryoneExceptExternalEdit {
    <#
    .SYNOPSIS
    "Everyone except external users" is not granted edit rights or higher on items.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4003',
        Title = '"Everyone except external users" granted edit rights or higher.',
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
        # Largest number of such grants at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100000000)]
        [int] $PassMaximum = 0,

        # Largest number of such grants at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100000000)]
        [int] $InvestigateMaximum = 50
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'SharedWithEveryoneExceptExternal'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        # An empty report is a good result here: nothing is shared with the group.
        $found = @($rows | Where-Object { [string](Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Role definition') -match 'Edit|Contribut|Full Control|Design|Owner|Write' })
        $full = @($found | Where-Object { [string](Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Role definition') -match 'Full Control' }).Count
        $value = $found.Count
        $finding = "$value of $($rows.Count) grants to 'Everyone except external users' in the report give edit rights or higher ($full give Full Control)."
        $band = Get-CopilotReadinessBand -Value $value -PassMark $PassMaximum -InvestigateMark $InvestigateMaximum
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }
        $passText = if ($PassMaximum -eq 0) { 'none' } else { "$PassMaximum or less" }
        $text += " Marks: passed at $passText, failed above $InvestigateMaximum."
        if ($rows.Count) {
            # Every permission level in the report with its number of grants, so the reader can judge levels this test does not count.
            $text += "`n`n| Permission level in the report | Grants | Counted as edit or higher |`n| --- | --- | --- |`n"
            foreach ($level in ($rows | Group-Object { ([string](Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Role definition')).Trim() } | Sort-Object Count -Descending)) {
                $text += "| $(if ($level.Name) { $level.Name } else { '(empty)' }) | $($level.Count) | $(if ($level.Name -match 'Edit|Contribut|Full Control|Design|Owner|Write') { 'Yes' } else { 'No' }) |`n"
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
