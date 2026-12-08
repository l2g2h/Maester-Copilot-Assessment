function Get-CopilotReadinessSiteSource {
    <#
    .SYNOPSIS
    Returns the SharePoint site list from the live connection, or from the Active sites export when SharePoint is not connected.

    .DESCRIPTION
    The site tests (sites with a label, inactive sites, storage on unlabelled sites) need one row per
    site. With a SharePoint Online connection the rows come from Get-CopilotReadinessSite. Without
    one, the Active sites export from the SharePoint admin center is read from the evidence folder
    and its rows are given the same property names, so a test reads both the same way:

      Url, SensitivityLabel, LastContentModifiedDate, StorageUsageCurrent (in MB)

    The two sources are not identical. The live list has the date of the last content change; the
    export has the date of the last activity, which includes viewing. The export also lists the
    sites the admin center shows, which can differ from the live list by a few system sites. Note
    says which source was used so the test can put it in its result.

    .OUTPUTS
    One object: Available, Sites, Source ('Live' or 'Export'), Note, Evidence (the evidence object when the export was looked for).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    if (Test-MtConnection -Service SharePointOnline) {
        return [pscustomobject]@{
            Available = $true
            Sites     = @(Get-CopilotReadinessSite)
            Source    = 'Live'
            Note      = 'Source: the SharePoint site list, read live.'
            Evidence  = $null
        }
    }

    $evidence = Get-CopilotReadinessEvidence -Kind 'ActiveSites'
    if (-not $evidence.Found) {
        return [pscustomobject]@{ Available = $false; Sites = @(); Source = $null; Note = $null; Evidence = $evidence }
    }
    $sites = foreach ($row in $evidence.Rows) {
        $gigabytes = Get-CopilotReadinessEvidenceValue -Row $row -Name 'Storage used (GB)' -As Number
        [pscustomobject]@{
            Url                     = Get-CopilotReadinessEvidenceValue -Row $row -Pattern '^(url|siteurl)$'
            SensitivityLabel        = Get-CopilotReadinessEvidenceValue -Row $row -Name 'Sensitivity'
            LastContentModifiedDate = Get-CopilotReadinessEvidenceValue -Row $row -Name 'Last activity (UTC)' -As Date
            StorageUsageCurrent     = if ($null -eq $gigabytes) { 0.0 } else { $gigabytes * 1024 }
        }
    }
    $note = "Source: the Active sites export ($($evidence.File), $(@($evidence.Rows).Count) rows), because SharePoint Online is not connected. Dates in the export are the last activity on a site, which includes viewing."
    if ($evidence.Note) { $note += " $($evidence.Note)" }
    [pscustomobject]@{ Available = $true; Sites = @($sites); Source = 'Export'; Note = $note; Evidence = $evidence }
}
