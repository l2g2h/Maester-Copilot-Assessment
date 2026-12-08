function Test-CopilotReadinessAutoLabelingEnforced {
    <#
    .SYNOPSIS
    At least one auto-labelling policy for sensitivity labels is enforced, not only simulated.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4016',
        Title = 'Automatic sensitivity labelling is enforced.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Sensitivity labels',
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

        if (-not (Get-Command -Name 'Get-AutoSensitivityLabelPolicy' -ErrorAction SilentlyContinue)) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'The command Get-AutoSensitivityLabelPolicy is not available in this Security & Compliance session, so auto-labelling policies cannot be read.'
            return $null
        }

        $policies = @(Get-AutoSensitivityLabelPolicy -ErrorAction Stop)
        $enforced = @($policies | Where-Object { "$($_.Mode)" -eq 'Enable' -and $_.Enabled -ne $false })

        $rows = foreach ($policy in ($policies | Sort-Object Name)) { "| $($policy.Name) | $($policy.Mode) |" }
        $table = if ($rows) { "`n`n| Policy | Mode |`n| --- | --- |`n" + ($rows -join "`n") } else { '' }

        if ($enforced.Count -gt 0) {
            Add-MtTestResultDetail -Result "Well done. $($enforced.Count) of $($policies.Count) auto-labelling policies are enforced.$table"
            return $true
        }
        if ($policies.Count -gt 0) {
            Add-MtTestResultDetail -Result "The tenant has $($policies.Count) auto-labelling policies, but none is enforced. A policy in simulation finds matching content and labels nothing.$table"
            return $false
        }
        Add-MtTestResultDetail -Result 'The tenant has no auto-labelling policy for sensitivity labels. Files are labelled only when a user chooses a label or a default label applies.'
        return $false
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
