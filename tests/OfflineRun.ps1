<#
.SYNOPSIS
Runs the pack inside Maester against made-up Microsoft Graph answers and checks the results.

.DESCRIPTION
No tenant is contacted. After Maester is loaded, three global functions stand in for the Microsoft Graph
module's commands (a function wins over a cmdlet of the same name): Get-MgContext, Get-MgEnvironment and
Invoke-MgGraphRequest. The last one answers from the made-up Contoso data in this file.

Three tenants are played:
- Configured: Copilot licences bought and mostly assigned, an AI Administrator, one risky Copilot user,
  Windows devices in Intune.
- NoCopilot: no Copilot licence at all.
- Refused: every Graph read fails.

Only the checks that read Microsoft Graph themselves are asserted. Checks that wrap Maester's own tests,
or that need Exchange Online, Security & Compliance, SharePoint, Dataverse or an exported report, are
expected to end as Investigate here, and never as Error.

.PARAMETER MaesterModule
Path to Maester.psd1.

.EXAMPLE
./tests/OfflineRun.ps1 -MaesterModule ../maester/powershell/Maester.psd1
#>
# The stand-ins must be global to win over the Microsoft Graph module's commands, they share the scenario through
# global variables, and they take the real commands' parameters without using most of them.
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidGlobalVars', '', Justification = 'Global stand-in functions for the Graph commands read the scenario from global variables.')]
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'The stand-ins accept the parameters of the commands they replace.')]
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $MaesterModule
)

$ErrorActionPreference = 'Stop'
$packPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'copilot-readiness'
Import-Module $MaesterModule -Force -WarningAction SilentlyContinue

# ---- Made-up Contoso data ----
$copilotSku = @{ skuId = '11111111-1111-1111-1111-111111111111'; skuPartNumber = 'Microsoft_365_Copilot'; capabilityStatus = 'Enabled'; consumedUnits = 9; prepaidUnits = @{ enabled = 10 }; servicePlans = @(@{ servicePlanName = 'M365_COPILOT_APPS'; servicePlanId = '44444444-4444-4444-4444-444444444444' }) }
$e5Sku = @{ skuId = '22222222-2222-2222-2222-222222222222'; skuPartNumber = 'SPE_E5'; capabilityStatus = 'Enabled'; consumedUnits = 20; prepaidUnits = @{ enabled = 25 }; servicePlans = @(
        # The two Entra ID plan IDs are Microsoft's published ones: Maester recognises the licence level by them.
        @{ servicePlanName = 'AAD_PREMIUM'; servicePlanId = '41781fb2-bc02-4b7c-bd55-b576c07bb09d' }
        @{ servicePlanName = 'AAD_PREMIUM_P2'; servicePlanId = 'eec0eb4f-6444-4f95-aba0-50c24d67f998' }
        @{ servicePlanName = 'MIP_S_CLP1'; servicePlanId = '55555555-5555-5555-5555-555555555555' }
        @{ servicePlanName = 'EXCHANGE_S_ENTERPRISE'; servicePlanId = '66666666-6666-6666-6666-666666666666' }
    ) }
$copilotUsers = 1..9 | ForEach-Object { @{ id = "aaaaaaaa-0000-0000-0000-00000000000$_"; displayName = "Contoso User $_"; userPrincipalName = "user$_@contoso.com"; accountEnabled = $true } }
$guests = @(@{ id = 'g1'; accountEnabled = $true }, @{ id = 'g2'; accountEnabled = $false }, @{ id = 'g3'; accountEnabled = $true })
$aiRole = @{ id = '33333333-3333-3333-3333-333333333333'; displayName = 'AI Administrator' }
# Windows devices in Intune: eight on Windows 11 builds the Copilot app supports and one on Windows 10 belong to
# Copilot licensed users (8 of 9 = 88.9%, the middle band); two more Windows 10 devices belong to other users.
$windowsDevices = @(
    1..8 | ForEach-Object { @{ id = "device-$_"; operatingSystem = 'Windows'; osVersion = $(if ($_ % 2) { '10.0.26100.2314' } else { '10.0.22631.4317' }); userId = "aaaaaaaa-0000-0000-0000-00000000000$_" } }
    @{ id = 'device-9'; operatingSystem = 'Windows'; osVersion = '10.0.19045.5131'; userId = 'aaaaaaaa-0000-0000-0000-000000000009' }
    @{ id = 'device-10'; operatingSystem = 'Windows'; osVersion = '10.0.19045.5131'; userId = 'bbbbbbbb-0000-0000-0000-000000000001' }
    @{ id = 'device-11'; operatingSystem = 'Windows'; osVersion = '10.0.19044.1288'; userId = 'bbbbbbbb-0000-0000-0000-000000000002' }
)

$global:CopilotOfflineScenario = 'Configured'
$global:CopilotOfflineData = @{
    Configured = @{
        'subscribedSkus'                 = @($copilotSku, $e5Sku)
        'users\?.*assignedLicenses'      = $copilotUsers
        'users\?.*userType'              = $guests
        'roleDefinitions'                = @($aiRole)
        'roleAssignments'                = @(@{ id = 'assignment-1'; principalId = 'aaaaaaaa-0000-0000-0000-000000000001'; roleDefinitionId = $aiRole.id })
        'identityProtection/riskyUsers'  = @(@{ id = 'aaaaaaaa-0000-0000-0000-000000000002'; riskLevel = 'high'; riskLastUpdatedDateTime = '2026-01-15T00:00:00Z' })
        'deviceManagement/managedDevices' = $windowsDevices
    }
    NoCopilot  = @{
        'subscribedSkus'                 = @($e5Sku)
        'users\?.*assignedLicenses'      = @()
        'users\?.*userType'              = @()
        'roleDefinitions'                = @($aiRole)
        'roleAssignments'                = @()
        'identityProtection/riskyUsers'  = @()
        # No licence, so the whole fleet is graded: 8 of 11 supported = 72.7%, below the fail mark.
        'deviceManagement/managedDevices' = $windowsDevices
    }
}

function global:Get-MgContext {
    [pscustomobject]@{ Account = 'adele@contoso.com'; TenantId = '00000000-0000-0000-0000-000000000001'; Environment = 'Global'; AuthType = 'Delegated'
        Scopes = @('Organization.Read.All', 'User.Read.All', 'RoleManagement.Read.Directory', 'IdentityRiskyUser.Read.All', 'Policy.Read.All', 'Directory.Read.All') }
}
function global:Get-MgEnvironment { param($Name) [pscustomobject]@{ Name = 'Global'; GraphEndpoint = 'https://graph.microsoft.com'; AzureADEndpoint = 'https://login.microsoftonline.com' } }
function global:Invoke-MgGraphRequest {
    param($Uri, $Method, $OutputType, $Headers, $Body, $ContentType, [switch] $SkipHttpErrorCheck, $StatusCodeVariable, $ResponseHeadersVariable)
    if ($global:CopilotOfflineScenario -eq 'Refused') { throw 'Insufficient privileges to complete the operation. (made-up answer)' }
    $address = [uri]::UnescapeDataString("$Uri") -replace '\+', ' '
    $value = @()
    foreach ($route in $global:CopilotOfflineData[$global:CopilotOfflineScenario].GetEnumerator()) {
        if ($address -match $route.Key) { $value = @($route.Value); break }
    }
    $answer = @{ '@odata.context' = 'https://graph.microsoft.com/v1.0/$metadata'; value = $value }
    if ("$OutputType" -eq 'PSObject') { $answer | ConvertTo-Json -Depth 8 | ConvertFrom-Json } else { $answer }
}

# ---- What each made-up tenant must give ----
$expected = @{
    Configured = @{ '1001' = 'Passed'; '1005' = 'Passed'; '1007' = 'Passed'; '2004' = 'Passed'; '2009' = 'Failed'; '3006' = 'Investigate'; '5001' = 'Passed' }
    NoCopilot  = @{ '1001' = 'Investigate'; '1005' = 'Passed'; '1007' = 'Passed'; '2004' = 'Passed'; '2009' = 'Investigate'; '3006' = 'Failed'; '5001' = 'Investigate' }
    Refused    = @{ '1001' = 'Investigate'; '1005' = 'Investigate'; '1007' = 'Investigate'; '2004' = 'Investigate'; '2009' = 'Investigate'; '3006' = 'Investigate'; '5001' = 'Investigate' }
}
$testCount = @(Get-ChildItem (Join-Path $packPath 'tests') -Filter 'Test.*.ps1').Count
$problems = [System.Collections.Generic.List[string]]::new()

foreach ($scenario in 'Configured', 'NoCopilot', 'Refused') {
    $global:CopilotOfflineScenario = $scenario
    if (Get-Command -Name Clear-MtGraphCache -ErrorAction SilentlyContinue) { Clear-MtGraphCache }
    $config = @{ GlobalSettings = @{ 'CopilotReadiness.EvidencePath' = (Join-Path ([System.IO.Path]::GetTempPath()) 'copilot-offline-no-evidence') } }
    $rows = @(Invoke-MtTest -Path $packPath -Config $config -WarningAction SilentlyContinue)
    $counts = ($rows | Group-Object Result | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ' '
    Write-Host "${scenario}: $counts"

    if ($rows.Count -ne $testCount) { $problems.Add("${scenario}: expected $testCount rows, got $($rows.Count).") }
    foreach ($row in $rows | Where-Object { "$($_.Result)" -in 'Error', 'NotRun' }) { $problems.Add("${scenario}: $($row.Id) ended as $($row.Result).") }
    foreach ($number in $expected[$scenario].Keys | Sort-Object) {
        $row = $rows | Where-Object Id -EQ "MP.COPILOT.$number"
        if ("$($row.Result)" -ne $expected[$scenario][$number]) {
            $problems.Add("${scenario}: MP.COPILOT.$number should be $($expected[$scenario][$number]), got $($row.Result). $("$($row.ResultDetail.TestResult)".Trim() -replace '\s+', ' ' | ForEach-Object { $_.Substring(0, [math]::Min(160, $_.Length)) })")
        }
    }
    if ($scenario -eq 'Refused') {
        # A refused read is "could not run": the result text must start with the words other tools look for.
        foreach ($number in $expected.Refused.Keys) {
            $row = $rows | Where-Object Id -EQ "MP.COPILOT.$number"
            if ("$($row.ResultDetail.TestResult)".Trim() -notlike 'To verify: this test could not run*') { $problems.Add("Refused: MP.COPILOT.$number does not start with 'To verify: this test could not run'.") }
        }
    }
}

Remove-Item Function:\Get-MgContext, Function:\Get-MgEnvironment, Function:\Invoke-MgGraphRequest -ErrorAction SilentlyContinue
if ($problems.Count -gt 0) { $problems | ForEach-Object { Write-Host "PROBLEM: $_" }; throw "$($problems.Count) problem(s) in the offline run." }
Write-Host 'Offline run: every expectation met.'
