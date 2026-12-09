function Test-CopilotReadinessLicensePoolAssigned {
    <#
    .SYNOPSIS
    Most purchased Microsoft 365 Copilot licences are assigned to users.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1001',
        Title = 'Purchased Microsoft 365 Copilot licences are assigned.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Licensing',
        Area = 'Licensing and prerequisites',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Share of purchased licences that must be assigned for the test to pass. The pack's own convention, not a Microsoft limit.
        [ValidateRange(1, 100)]
        [int] $MinimumAssignedPercent = 90
    )

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }

        $skus = @(Get-CopilotReadinessSku)
        if ($skus.Count -eq 0) {
            Write-CopilotReadinessLicenceMissing -Kind Copilot -Detail 'The tenant has no subscription that includes Microsoft 365 Copilot, so there is no licence pool to measure.'
            return $false
        }

        $purchased = 0
        $assigned = 0
        $rows = foreach ($sku in $skus) {
            $enabled = [int]$sku.prepaidUnits.enabled
            $consumed = [int]$sku.consumedUnits
            $purchased += $enabled
            $assigned += $consumed
            "| $($sku.skuPartNumber) | $enabled | $consumed | $($enabled - $consumed) |"
        }

        if ($purchased -le 0) {
            Write-CopilotReadinessLicenceMissing -Kind Copilot -Detail 'The Copilot subscriptions in the tenant report no enabled licences, so there is no licence pool to measure.'
            return $false
        }

        $percent = [math]::Round(100.0 * $assigned / $purchased, 1)
        $passed = $percent -ge $MinimumAssignedPercent

        $summary = if ($passed) {
            "Well done. $percent% of the purchased Microsoft 365 Copilot licences are assigned ($assigned of $purchased)."
        } else {
            "Only $percent% of the purchased Microsoft 365 Copilot licences are assigned ($assigned of $purchased). The pass mark is $MinimumAssignedPercent%."
        }
        $table = "| Subscription | Purchased | Assigned | Unassigned |`n| --- | --- | --- | --- |`n" + ($rows -join "`n")
        Add-MtTestResultDetail -Result "$summary`n`n$table"

        return $passed
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
