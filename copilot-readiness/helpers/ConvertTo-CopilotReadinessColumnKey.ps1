function ConvertTo-CopilotReadinessColumnKey {
    <#
    .SYNOPSIS
    Reduces a column heading to lower-case letters and digits, so headings compare whatever their case, spacing or punctuation.

    .EXAMPLE
    ConvertTo-CopilotReadinessColumnKey 'Last activity date (UTC)'

    Returns lastactivitydateutc.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Position = 0)]
        [AllowNull()]
        [AllowEmptyString()]
        [string] $Text
    )

    if ([string]::IsNullOrEmpty($Text)) { return '' }
    ($Text.ToLowerInvariant() -replace '[^a-z0-9]', '')
}
