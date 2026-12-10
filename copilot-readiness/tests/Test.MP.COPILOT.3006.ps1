function Test-CopilotReadinessWindowsVersion {
    <#
    .SYNOPSIS
    Windows devices managed by Intune run a Windows version the Microsoft Copilot app supports (Windows 11, version 22H2 or later).

    .DESCRIPTION
    Grades the Windows devices whose primary user holds a Microsoft 365 Copilot licence, and shows the
    figures for every Windows device in Intune as information. When no licensed user has a Windows device
    in Intune (for example before any licence is bought), every Windows device is graded instead.
    Device names are not written to the result, only counts per Windows build.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.3006',
        Title = 'Windows devices run a version the Copilot app supports.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Windows',
        Area = 'Device, app, and network readiness',
        ResourceType = 'Device',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        # Share of graded devices on a supported version at which the test passes. The pack's own convention, not a Microsoft limit.
        [ValidateRange(0, 100)]
        [int] $PassMinimumPercent = 95,

        # Share of graded devices on a supported version at which the result is Investigate instead of Failed. The pack's own convention.
        [ValidateRange(0, 100)]
        [int] $InvestigateMinimumPercent = 80,

        # Lowest Windows build that counts as supported. 22621 is Windows 11, version 22H2, the version Microsoft names for the Copilot app.
        [int] $MinimumBuild = 22621
    )

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }

        $devices = @(Invoke-MtGraphRequest -RelativeUri 'deviceManagement/managedDevices' -Filter "operatingSystem eq 'Windows'" -Select 'id', 'operatingSystem', 'osVersion', 'userId')
        if ($devices.Count -eq 0) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'Intune manages no Windows device in this tenant, so there is no Windows version to judge.'
            return $null
        }

        # The build is the third part of the version Intune reports, for example 10.0.22631.4317.
        $names = @{ 22000 = 'Windows 11, version 21H2'; 22621 = 'Windows 11, version 22H2'; 22631 = 'Windows 11, version 23H2'; 26100 = 'Windows 11, version 24H2'; 26200 = 'Windows 11, version 25H2' }
        $rows = foreach ($device in $devices) {
            $parts = "$($device.osVersion)" -split '\.'
            $build = 0
            $readable = ($parts.Count -ge 3) -and [int]::TryParse($parts[2], [ref]$build)
            [pscustomobject]@{ UserId = "$($device.userId)"; Build = $(if ($readable) { $build } else { $null }); Supported = ($readable -and $build -ge $MinimumBuild) }
        }

        $licensedIds = @{}
        foreach ($user in @(Get-CopilotReadinessLicensedUser)) { if ($user.id) { $licensedIds["$($user.id)"] = $true } }
        $licensedDevices = @($rows | Where-Object { $_.UserId -and $licensedIds.ContainsKey($_.UserId) })

        if ($licensedDevices.Count -gt 0) {
            $graded = $licensedDevices
            $basis = "the $($graded.Count) Windows devices whose primary user holds a Microsoft 365 Copilot licence"
        }
        else {
            $graded = @($rows)
            $basis = if ($licensedIds.Count -eq 0) { "all $($graded.Count) Windows devices in Intune, because no user holds a Microsoft 365 Copilot licence yet" }
            else { "all $($graded.Count) Windows devices in Intune, because no Copilot licensed user is the primary user of a Windows device there" }
        }

        $supported = @($graded | Where-Object Supported).Count
        $percent = [math]::Round(100.0 * $supported / $graded.Count, 1)
        $band = Get-CopilotReadinessBand -Value $percent -PassMark $PassMinimumPercent -InvestigateMark $InvestigateMinimumPercent -HigherIsBetter

        $marks = "Marks: passed at $PassMinimumPercent% or more, failed below $InvestigateMinimumPercent%; these are this pack's conventions, not Microsoft limits."
        $finding = "$percent% run Windows build $MinimumBuild or later ($supported of $($graded.Count)). Graded: $basis. $marks"
        $text = switch ($band) {
            'Passed' { "Well done. $finding" }
            'Investigate' { "To look into. $finding" }
            default { $finding }
        }

        $text += "`n`nEvery Windows device in Intune, by build:`n`n| Windows build | Devices | Supported by the Copilot app |`n| --- | --- | --- |`n"
        foreach ($group in ($rows | Group-Object Build | Sort-Object { [int]$_.Name })) {
            if ([string]::IsNullOrEmpty($group.Name)) { $text += "| Version not readable | $($group.Count) | Not known |`n"; continue }
            $number = [int]$group.Name
            $label = if ($names.ContainsKey($number)) { "$number ($($names[$number]))" } elseif ($number -lt 22000) { "$number (Windows 10 or earlier)" } else { "$number" }
            $text += "| $label | $($group.Count) | $(if ($number -ge $MinimumBuild) { 'Yes' } else { 'No' }) |`n"
        }
        $text += "`nMicrosoft names Windows 11, version 22H2 or later for the Microsoft Copilot app. Device names are left out of this result; filter the Windows devices list in the Intune admin center by OS version to find them."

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
