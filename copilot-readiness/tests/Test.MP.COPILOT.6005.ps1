function Test-CopilotReadinessChatUse {
    <#
    .SYNOPSIS
    Shows how much Copilot Chat is used, from the Copilot Chat usage report. For information.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.6005',
        Title = 'Copilot Chat use.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Adoption',
        Area = 'Adoption and operating model',
        ResourceType = 'User',
        Severity = 'Info',
        Tag = ('Information', 'Evidence'),
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # A user counts as a regular user from this many active days in the report period. The pack's own convention.
        [ValidateRange(1, 365)]
        [int] $RegularDays = 10
    )

    try {
        $evidence = Get-CopilotReadinessEvidence -Kind 'CopilotChat'
        if (-not $evidence.Found) { Write-CopilotReadinessEvidenceMissing -Evidence $evidence; return $false }
        $rows = @($evidence.Rows)

        $active = @($rows | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Prompts submitted' -As Number) -gt 0 })
        $prompts = [double](($active | ForEach-Object { Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Prompts submitted' -As Number } | Measure-Object -Sum).Sum)
        $regular = @($active | Where-Object { (Get-CopilotReadinessEvidenceValue -Row $_ -Name 'Active usage days' -As Number) -ge $RegularDays }).Count

        $text = "For information. $($active.Count) of the $($rows.Count) users in the Copilot Chat report submitted prompts in the report period, $prompts prompts in all. $regular of them were active on $RegularDays or more days."
        $text += " People who already use Copilot Chat regularly are natural candidates for a Microsoft 365 Copilot licence."
        $text += "`n`nSource: $($evidence.File), $($rows.Count) rows."
        if ($evidence.Note) { $text += " $($evidence.Note)" }
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
