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

    .PARAMETER Name
    The kind to return. Without it, every kind is returned.

    .OUTPUTS
    Objects with Name, Title, Patterns (each must match a heading key), Portal (where to export it) and Link (Microsoft's page about the report).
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
            Portal   = 'Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Readiness tab > Export'
            Link     = 'https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness'
        }
        [pscustomobject]@{
            Name     = 'CopilotUsage'
            Title    = 'Microsoft 365 Copilot usage report'
            Patterns = @('^lastactivitydate(utc)?$', '^promptssubmitted(forallapps|anyapp)$')
            Portal   = 'Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Usage tab > Export'
            Link     = 'https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-usage'
        }
    )
    if ($Name) { return $kinds | Where-Object { $_.Name -eq $Name } }
    $kinds
}
