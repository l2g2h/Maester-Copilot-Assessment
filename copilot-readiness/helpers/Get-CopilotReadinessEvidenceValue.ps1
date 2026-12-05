function Get-CopilotReadinessEvidenceValue {
    <#
    .SYNOPSIS
    Reads one column of an export row, by Microsoft's column heading, and converts it.

    .DESCRIPTION
    The heading is matched whatever its case, spacing or punctuation. -Pattern instead matches the
    first heading whose key (lower-case letters and digits) matches a regular expression, for columns
    whose wording differs between exports.

    .PARAMETER As
    Text (default), Flag (True/Yes/1 give $true, False/No/0 give $false, anything else $null),
    Number (anything that is not a number gives $null) or Date (anything that is not a date gives $null).

    .EXAMPLE
    Get-CopilotReadinessEvidenceValue -Row $row -Name 'Has Copilot license assigned' -As Flag
    #>
    [CmdletBinding(DefaultParameterSetName = 'Name')]
    [OutputType([object])]
    param(
        [Parameter(Mandatory)]
        [object] $Row,

        [Parameter(Mandatory, ParameterSetName = 'Name')]
        [string] $Name,

        [Parameter(Mandatory, ParameterSetName = 'Pattern')]
        [string] $Pattern,

        [ValidateSet('Text', 'Flag', 'Number', 'Date')]
        [string] $As = 'Text'
    )

    $property = $null
    foreach ($candidate in $Row.PSObject.Properties) {
        $key = ConvertTo-CopilotReadinessColumnKey $candidate.Name
        if (($PSCmdlet.ParameterSetName -eq 'Name' -and $key -eq (ConvertTo-CopilotReadinessColumnKey $Name)) -or
            ($PSCmdlet.ParameterSetName -eq 'Pattern' -and $key -match $Pattern)) {
            $property = $candidate
            break
        }
    }
    if (-not $property) { return $null }
    $text = ([string]$property.Value).Trim()

    switch ($As) {
        'Flag' {
            if ($text -in 'true', 'yes', '1', 'y') { return $true }
            if ($text -in 'false', 'no', '0', 'n') { return $false }
            return $null
        }
        'Number' {
            $number = 0.0
            if ([double]::TryParse($text, [System.Globalization.NumberStyles]::Any, [cultureinfo]::InvariantCulture, [ref]$number)) { return $number }
            return $null
        }
        'Date' {
            $date = [datetime]::MinValue
            if ($text -and [datetime]::TryParse($text, [cultureinfo]::InvariantCulture, [System.Globalization.DateTimeStyles]::AssumeUniversal -bor [System.Globalization.DateTimeStyles]::AdjustToUniversal, [ref]$date)) { return $date }
            return $null
        }
        default { return $text }
    }
}
