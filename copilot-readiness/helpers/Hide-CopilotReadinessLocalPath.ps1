function Hide-CopilotReadinessLocalPath {
    <#
    .SYNOPSIS
    Shortens folder paths in result text so a report does not show who ran the assessment or how their PC is laid out.

    .DESCRIPTION
    Result text ends up in results files and in documents made for a customer. A full path such as
    C:\Users\<name>\...\Evidence shows the Windows user name and the folder layout of the PC the run was made on.

    -Path shortens one known folder: a folder inside the folder the run was started from is written relative to it
    (.\Evidence); any other folder is written as its last part only (...\Evidence).

    -Text shortens every path under a user profile found in a piece of text (C:\Users\<name>\..., /home/<name>/...,
    /Users/<name>/...) to its last part. It is used for error messages, whose wording this pack does not control.

    .OUTPUTS
    System.String
    #>
    [CmdletBinding(DefaultParameterSetName = 'Path')]
    [OutputType([string])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Path')]
        [AllowEmptyString()]
        [string] $Path,

        [Parameter(Mandatory, ParameterSetName = 'Text')]
        [AllowEmptyString()]
        [string] $Text
    )

    if ($PSCmdlet.ParameterSetName -eq 'Path') {
        if ([string]::IsNullOrWhiteSpace($Path)) { return $Path }
        $separator = if ($Path -match '\\') { '\' } else { '/' }
        $full = $Path.TrimEnd('\', '/')
        $here = "$((Get-Location).ProviderPath)".TrimEnd('\', '/')
        if ($here -and $full.StartsWith($here + $separator, [System.StringComparison]::OrdinalIgnoreCase)) {
            return '.' + $full.Substring($here.Length)
        }
        if ($full -notmatch '[\\/]') { return $full }
        return '...' + $separator + ($full -split '[\\/]')[-1]
    }

    if ([string]::IsNullOrEmpty($Text)) { return $Text }
    $shorten = {
        param($match)
        $value = $match.Value.TrimEnd('\', '/', '.', ',', ';', ':', ')')
        $rest = $match.Value.Substring($value.Length)
        $separator = if ($value -match '\\') { '\' } else { '/' }
        '...' + $separator + ($value -split '[\\/]')[-1] + $rest
    }
    $result = [regex]::Replace($Text, '(?i)\b[a-z]:\\Users\\[^\\\s`''"<>|*?]+(?:\\[^\\\s`''"<>|*?]+)*\\?', $shorten)
    [regex]::Replace($result, '(?<![\w.])/(?:home|Users)/[^/\s`''"<>|*?]+(?:/[^/\s`''"<>|*?]+)*/?', $shorten)
}
