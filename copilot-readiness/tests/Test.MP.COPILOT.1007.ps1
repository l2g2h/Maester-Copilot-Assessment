function Test-CopilotReadinessOwnedFeature {
    <#
    .SYNOPSIS
    Lists the Copilot-related security and governance features the tenant's subscriptions include. For information.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1007',
        Title = 'Copilot-related features included in the tenant''s subscriptions.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Licensing',
        Area = 'Licensing and prerequisites',
        ResourceType = 'Tenant',
        Severity = 'Info',
        Tag = 'Information',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }

        # Service plan names and friendly names are Microsoft's, from
        # https://learn.microsoft.com/entra/identity/users/licensing-service-plan-reference
        $features = [ordered]@{
            'AAD_PREMIUM'                        = 'Microsoft Entra ID P1 (Conditional Access)'
            'AAD_PREMIUM_P2'                     = 'Microsoft Entra ID P2 (risk-based access, Privileged Identity Management)'
            'Entra_Identity_Governance'          = 'Microsoft Entra ID Governance'
            'MIP_S_CLP1'                         = 'Information Protection for Office 365 - Standard (sensitivity labels)'
            'MIP_S_CLP2'                         = 'Information Protection for Office 365 - Premium (automatic labelling)'
            'INSIDER_RISK'                       = 'Microsoft Insider Risk Management'
            'MICROSOFT_COMMUNICATION_COMPLIANCE' = 'Microsoft 365 Communication Compliance'
            'RECORDS_MANAGEMENT'                 = 'Microsoft Records Management'
            'M365_ADVANCED_AUDITING'             = 'Microsoft 365 Advanced Auditing'
            'TEAMSPRO_MGMT'                      = 'Microsoft Teams Premium Intelligent'
        }

        $skus = @(Invoke-MtGraphRequest -RelativeUri 'subscribedSkus')
        $rows = foreach ($plan in $features.Keys) {
            $inSkus = @($skus | Where-Object {
                    $_.capabilityStatus -eq 'Enabled' -and @($_.servicePlans | Where-Object { $_.servicePlanName -eq $plan }).Count -gt 0
                } | ForEach-Object { $_.skuPartNumber })
            $state = if ($inSkus.Count -gt 0) { 'Yes' } else { 'No' }
            "| $($features[$plan]) | $state | $($inSkus -join ', ') |"
        }

        $text = "For information. These are the features, by Microsoft's service plan, that the tenant's active subscriptions include. A feature that is included may still need to be assigned to users and configured.`n`n"
        $text += "| Feature | Included | In subscription |`n| --- | --- | --- |`n" + ($rows -join "`n")
        Add-MtTestResultDetail -Result $text
        return $true
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
