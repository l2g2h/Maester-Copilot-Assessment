function Get-CopilotReadinessCsvHeading {
    <#
    .SYNOPSIS
    Splits the first row of a comma-separated file into its column headings.

    .DESCRIPTION
    Handles headings in double quotes, commas inside quoted headings and a byte order mark at the start
    of the row. Used to recognise an export without reading the whole file.

    .EXAMPLE
    Get-CopilotReadinessCsvHeading -Line 'User Principal Name,"Last activity date (UTC)"'
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Line
    )

    $text = $Line.TrimStart([char]0xFEFF)
    if ([string]::IsNullOrWhiteSpace($text)) { return @() }
    $headings = [System.Collections.Generic.List[string]]::new()
    foreach ($match in [regex]::Matches($text, '(?:^|,)\s*(?:"((?:[^"]|"")*)"|([^,]*))')) {
        $value = if ($match.Groups[1].Success) { $match.Groups[1].Value -replace '""', '"' } else { $match.Groups[2].Value }
        $headings.Add($value.Trim())
    }
    $headings.ToArray()
}
