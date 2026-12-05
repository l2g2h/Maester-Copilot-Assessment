function Get-CopilotReadinessSku {
    <#
    .SYNOPSIS
    Returns the tenant's subscriptions that include Microsoft 365 Copilot.

    .DESCRIPTION
    Reads the subscribed SKUs through Maester's session cache and keeps those that carry a
    Microsoft 365 Copilot service plan. The service plan names are Microsoft's own, from
    "Product names and service plan identifiers for licensing":
    https://learn.microsoft.com/entra/identity/users/licensing-service-plan-reference

    .OUTPUTS
    The matching subscribedSku objects. Nothing when the tenant has no Copilot subscription.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    $copilotPlans = @('M365_COPILOT_APPS', 'M365_COPILOT_BUSINESS_CHAT')
    $skus = @(Invoke-MtGraphRequest -RelativeUri 'subscribedSkus')
    @($skus | Where-Object {
            $planNames = @($_.servicePlans | ForEach-Object { $_.servicePlanName })
            @($planNames | Where-Object { $_ -in $copilotPlans }).Count -gt 0
        })
}
