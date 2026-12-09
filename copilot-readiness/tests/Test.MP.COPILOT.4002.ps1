function Test-CopilotReadinessWidePrivateSite {
    <#
    .SYNOPSIS
    No private SharePoint site is reachable by a very large number of users.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4002',
        Title = 'Private SharePoint sites reachable by very many users.',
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
        # A site or account counts when at least this many users have access to it. The pack's own convention.
        [ValidateRange(1, 1000000)]
        [int] $UserCount = 1000,

        # Largest number of such sites at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100000)]
        [int] $PassMaximum = 0,

        # Largest number of such sites at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100000)]
        [int] $InvestigateMaximum = 10
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'SitePermissionsSharePoint'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)
        if ($rows.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "The report ($($evidence.File)) has no rows, so there is nothing to measure."
            return $null
        }
        $found = @($rows | Where-Object {
                (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Site privacy') -eq 'Private' -and
                (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Number of users having access' -As Number) -ge $UserCount
            })
        $value = $found.Count
        $finding = "$value private SharePoint sites in the report are reachable by $UserCount or more users."
        $band = Get-CopilotReadinessBand -Value $value -PassMark $PassMaximum -InvestigateMark $InvestigateMaximum
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }
        $passText = if ($PassMaximum -eq 0) { 'none' } else { "$PassMaximum or less" }
        $text += " Marks: passed at $passText, failed above $InvestigateMaximum."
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
