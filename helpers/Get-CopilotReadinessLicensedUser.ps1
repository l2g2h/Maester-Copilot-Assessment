function Get-CopilotReadinessLicensedUser {
    <#
    .SYNOPSIS
    Returns the users who hold a licence that includes Microsoft 365 Copilot.

    .DESCRIPTION
    Finds the tenant's Copilot subscriptions with Get-CopilotReadinessSku and asks Microsoft Graph
    for the users assigned each one. Reads through Maester's session cache.

    .OUTPUTS
    User objects with id, displayName, userPrincipalName and accountEnabled; one per user.
    #>
    [CmdletBinding()]
    [OutputType([object[]])]
    param()

    $seen = @{}
    foreach ($sku in @(Get-CopilotReadinessSku)) {
        $users = @(Invoke-MtGraphRequest -RelativeUri 'users' -Filter "assignedLicenses/any(l:l/skuId eq $($sku.skuId))" -Select 'id', 'displayName', 'userPrincipalName', 'accountEnabled')
        foreach ($user in $users) {
            if ($user.id -and -not $seen.ContainsKey($user.id)) {
                $seen[$user.id] = $user
            }
        }
    }
    @($seen.Values)
}
