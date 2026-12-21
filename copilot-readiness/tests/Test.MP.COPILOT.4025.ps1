function Test-CopilotReadinessAuditRetention {
    <#
    .SYNOPSIS
    Lists the organisation's audit log retention policies; with none, audit records are kept only for Microsoft's default period.

    .DESCRIPTION
    Reads the custom audit log retention policies from Security & Compliance PowerShell. With at least one
    policy the result is Passed and lists them. With none it is Investigate: Microsoft's defaults then
    apply. The check never fails outright, because Microsoft gives no target retention period.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4025',
        Title = 'Audit log retention is set deliberately.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Audit',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'SecurityCompliance')) { return $false }

        if (-not (Get-Command -Name Get-UnifiedAuditLogRetentionPolicy -ErrorAction SilentlyContinue)) {
            $text = "To verify: this test could not run. The command ``Get-UnifiedAuditLogRetentionPolicy`` is not available to the signed-in account.`n`n"
            $text += 'Security & Compliance PowerShell offers a command only to accounts whose roles allow it. Run the assessment as an account that may read audit log retention policies, or look at them by hand in the Microsoft Purview portal under **Audit** > **Audit retention policies**.'
            Add-MtTestResultDetail -Investigate -Result $text
            return $false
        }

        $policies = @(Get-UnifiedAuditLogRetentionPolicy -ErrorAction Stop)
        $defaults = "Microsoft's defaults: audit records are kept for 180 days; for users with a licence that includes Audit (Premium), Microsoft Entra, Exchange, SharePoint and OneDrive records are kept for one year and all other records for 180 days."

        if ($policies.Count -eq 0) {
            $text = "To look into. The organisation has no audit log retention policy of its own, so every audit record is kept only for Microsoft's default period. $defaults`n`n"
            $text += 'Decide how far back an investigation must be able to look, for example after an incident that involves Copilot or an agent, and whether the default is enough. Microsoft gives no target period; this check never fails outright.'
            Add-MtTestResultDetail -Investigate -Result $text
            return $false
        }

        $text = "The organisation has $($policies.Count) audit log retention $(if ($policies.Count -eq 1) { 'policy' } else { 'policies' }) of its own. Check that the records you would need in an investigation are covered for long enough. $defaults`n`n"
        $text += "| Policy | Priority | Kept for | Record types | Activities | Limited to named users |`n| --- | --- | --- | --- | --- | --- |`n"
        foreach ($policy in ($policies | Sort-Object { [int]$_.Priority })) {
            $recordTypes = @($policy.RecordTypes) -join ', '
            $operations = @($policy.Operations) -join ', '
            $text += "| $($policy.Name) | $($policy.Priority) | $($policy.RetentionDuration) | $(if ($recordTypes) { $recordTypes } else { 'All' }) | $(if ($operations) { $operations } else { 'All' }) | $(if (@($policy.UserIds).Count) { 'Yes' } else { 'No' }) |`n"
        }
        $text += "`nMicrosoft's own default policy is not in this list; the command does not return it."
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
