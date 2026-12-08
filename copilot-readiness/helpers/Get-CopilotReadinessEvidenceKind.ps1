function Get-CopilotReadinessEvidenceKind {
    <#
    .SYNOPSIS
    Returns the kinds of portal export this pack can read, and how each is recognised.

    .DESCRIPTION
    Some Copilot readiness data has no interface this pack can read during a run: it is only available
    as a file exported from a Microsoft admin center. Each kind listed here is one such export. A file
    is recognised by the column headings in its first row, never by its name, so an export keeps
    working after it is renamed.

    Each heading is first reduced to its lower-case letters and digits (ConvertTo-CopilotReadinessColumnKey),
    and a kind lists regular expressions that must each match one of those keys. Expressions, because
    Microsoft words the same column differently in different places: its documentation says
    "Has Copilot license been assigned" and "Prompts submitted (any app)" where exported files have been
    seen with "Has Copilot license assigned" and "Prompts submitted for All Apps". When Microsoft changes
    a heading, change it here only.

    Some reports come in variants with the same columns: the site permissions report exists for
    SharePoint sites and for OneDrive accounts, and the shared-items report exists for "Everyone except
    external users" and for "Everyone". A kind for one variant names a column (VariantColumn, a regular
    expression on the heading key), a regular expression for its values (VariantValue), how many of the
    first 200 rows must match (VariantRule: Majority or Any) and whether a match makes the file this
    kind (VariantExpected).

    .PARAMETER Name
    The kind to return. Without it, every kind is returned.

    .OUTPUTS
    Objects with Name, Title, Patterns (each must match a heading key), the optional variant
    properties (VariantColumn, VariantValue, VariantRule, VariantExpected), Portal (where to export it) and Link (Microsoft's page about the report).
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [string] $Name
    )

    $kinds = @(
        [pscustomobject]@{
            Name     = 'CopilotReadiness'
            Title    = 'Microsoft 365 Copilot readiness report'
            Patterns = @('^useseligibleupdatechannel$', '^hascopilotlicen[sc]e(been)?assigned$')
            VariantColumn = $null
            VariantValue = $null
            VariantRule = $null
            VariantExpected = $null
            Portal   = 'Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Readiness tab > Export'
            Link     = 'https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness'
        }
        [pscustomobject]@{
            Name     = 'CopilotUsage'
            Title    = 'Microsoft 365 Copilot usage report'
            Patterns = @('^lastactivitydate(utc)?$', '^promptssubmitted(forallapps|anyapp)$')
            VariantColumn = $null
            VariantValue = $null
            VariantRule = $null
            VariantExpected = $null
            Portal   = 'Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Usage tab > Export'
            Link     = 'https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-usage'
        }
        [pscustomobject]@{
            Name            = 'SitePermissionsSharePoint'
            Title           = 'Data access governance site permissions report for SharePoint'
            Patterns        = @('^numberofusershavingaccess$', '^itemswithuniquepermissionscount$')
            VariantColumn   = '^siteurl$'
            VariantValue    = '-my\.sharepoint\.'
            VariantRule     = 'Majority'
            VariantExpected = $false
            Portal          = 'SharePoint admin center > Reports > Data access governance > Site permissions across your organization > Download (or the run script switch -RequestOversharingReports)'
            Link            = 'https://learn.microsoft.com/sharepoint/data-access-governance-site-permissions-report'
        }
        [pscustomobject]@{
            Name            = 'SitePermissionsOneDrive'
            Title           = 'Data access governance site permissions report for OneDrive'
            Patterns        = @('^numberofusershavingaccess$', '^itemswithuniquepermissionscount$')
            VariantColumn   = '^siteurl$'
            VariantValue    = '-my\.sharepoint\.'
            VariantRule     = 'Majority'
            VariantExpected = $true
            Portal          = 'SharePoint admin center > Reports > Data access governance > Site permissions across your organization > Download (or the run script switch -RequestOversharingReports)'
            Link            = 'https://learn.microsoft.com/sharepoint/data-access-governance-site-permissions-report'
        }
        [pscustomobject]@{
            Name            = 'SharedWithEveryoneExceptExternal'
            Title           = 'Data access governance report of content shared with "Everyone except external users"'
            Patterns        = @('^roledefinition$', '^itemurl$', '^parentgrouptype$')
            VariantColumn   = '^recipient$'
            VariantValue    = 'except external'
            VariantRule     = 'Any'
            VariantExpected = $true
            Portal          = 'SharePoint admin center > Reports > Data access governance > Content shared with "Everyone except external users" or "Everyone" > Download (or the run script switch -RequestOversharingReports)'
            Link            = 'https://learn.microsoft.com/sharepoint/data-access-governance-detailed-eeeu-everyone-permissions-report'
        }
        [pscustomobject]@{
            Name            = 'SharedWithEveryone'
            Title           = 'Data access governance report of content shared with "Everyone"'
            Patterns        = @('^roledefinition$', '^itemurl$', '^parentgrouptype$')
            VariantColumn   = '^recipient$'
            VariantValue    = 'except external'
            VariantRule     = 'Any'
            VariantExpected = $false
            Portal          = 'SharePoint admin center > Reports > Data access governance > Content shared with "Everyone except external users" or "Everyone" > Download (or the run script switch -RequestOversharingReports)'
            Link            = 'https://learn.microsoft.com/sharepoint/data-access-governance-detailed-eeeu-everyone-permissions-report'
        }
        [pscustomobject]@{
            Name            = 'AppsInventory'
            Title           = 'Microsoft 365 Apps inventory (devices)'
            Patterns        = @('^updatechannel$', '^lastcontact$')
            VariantColumn   = $null
            VariantValue    = $null
            VariantRule     = $null
            VariantExpected = $null
            Portal          = 'Microsoft 365 Apps admin center (https://config.office.com) > Inventory > Show all devices > Export'
            Link            = 'https://learn.microsoft.com/microsoft-365-apps/admin-center/inventory'
        }
        [pscustomobject]@{
            Name            = 'CopilotChat'
            Title           = 'Copilot Chat usage report'
            Patterns        = @('^promptssubmitted$', '^activeusagedays$', '^userprincipalname$')
            VariantColumn   = $null
            VariantValue    = $null
            VariantRule     = $null
            VariantExpected = $null
            Portal          = 'Microsoft 365 admin center > Reports > Usage > Copilot Chat > Export'
            Link            = 'https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-copilot-usage'
        }
        [pscustomobject]@{
            Name            = 'ActiveSites'
            Title           = 'SharePoint Active sites export'
            Patterns        = @('^lastactivityutc$', '^storageusedgb$', '^filesviewedoredited$')
            VariantColumn   = $null
            VariantValue    = $null
            VariantRule     = $null
            VariantExpected = $null
            Portal          = 'SharePoint admin center > Sites > Active sites > Export'
            Link            = 'https://learn.microsoft.com/sharepoint/site-lifecycle-management'
        }
    )
    if ($Name) { return $kinds | Where-Object { $_.Name -eq $Name } }
    $kinds
}
