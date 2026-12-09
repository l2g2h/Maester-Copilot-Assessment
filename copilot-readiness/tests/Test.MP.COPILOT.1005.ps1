function Test-CopilotReadinessNoDeviceBasedLicensing {
    <#
    .SYNOPSIS
    The tenant has no device-based Microsoft 365 Apps licences, which do not work with Copilot.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.1005',
        Title = 'Microsoft 365 Apps is not licensed per device where Copilot is used.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Prerequisites',
        Area = 'Licensing and prerequisites',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }

        # Microsoft 365 Apps for enterprise (device). String ID from Microsoft's licensing reference.
        $deviceSkuPartNumber = 'OFFICE_PROPLUS_DEVICE1'

        $skus = @(Invoke-MtGraphRequest -RelativeUri 'subscribedSkus')
        $deviceSkus = @($skus | Where-Object { $_.skuPartNumber -eq $deviceSkuPartNumber })
        $units = 0
        foreach ($sku in $deviceSkus) { $units += [int]$sku.prepaidUnits.enabled }

        if ($units -le 0) {
            Add-MtTestResultDetail -Result 'Well done. The tenant has no Microsoft 365 Apps for enterprise (device) licences.'
            return $true
        }

        # Owning the licence does not show which users rely on it, so a person has to look.
        Add-MtTestResultDetail -Investigate -Result "The tenant has $units Microsoft 365 Apps for enterprise (device) licences. Microsoft 365 Copilot is not available with device-based licensing, so confirm that every user who will get Copilot has a user-based Microsoft 365 Apps licence."
        return $false
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
