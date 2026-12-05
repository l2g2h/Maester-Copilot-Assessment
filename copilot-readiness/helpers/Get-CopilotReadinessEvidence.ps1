function Get-CopilotReadinessEvidence {
    <#
    .SYNOPSIS
    Finds one kind of portal export in the evidence folder and returns its rows.

    .DESCRIPTION
    The evidence folder is the folder named by the setting CopilotReadiness.EvidencePath; when the
    setting is empty it is the folder Evidence in the current folder. Every .csv file directly in it
    is looked at once: the first row is read and compared with the kinds from
    Get-CopilotReadinessEvidenceKind. When several files are the same kind, the one changed most
    recently is used and the others are named in Note.

    Nothing is written, and nothing is read outside that folder. The files stay where they are.

    .PARAMETER Kind
    The kind of export, a Name from Get-CopilotReadinessEvidenceKind.

    .OUTPUTS
    One object: Found, Kind, Title, Folder, File (name only), Rows, Note, Portal, Link.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [string] $Kind
    )

    $rule = Get-CopilotReadinessEvidenceKind -Name $Kind
    if (-not $rule) { throw "Unknown evidence kind '$Kind'." }

    $folder = [string](Get-MtSetting -Name 'CopilotReadiness.EvidencePath' -Default '')
    if ([string]::IsNullOrWhiteSpace($folder)) { $folder = Join-Path (Get-Location).ProviderPath 'Evidence' }

    $result = [pscustomobject]@{
        Found  = $false
        Kind   = $rule.Name
        Title  = $rule.Title
        Folder = $folder
        File   = $null
        Rows   = @()
        Note   = $null
        Portal = $rule.Portal
        Link   = $rule.Link
    }

    if (-not (Test-Path -LiteralPath $folder -PathType Container)) {
        $result.Note = "The evidence folder does not exist: $folder"
        return $result
    }

    $files = @(Get-ChildItem -LiteralPath $folder -Filter '*.csv' -File | Sort-Object LastWriteTimeUtc -Descending)

    # The index of which file is which kind is kept for the session, and rebuilt when the folder's files change.
    $signature = "$folder|" + (($files | ForEach-Object { "$($_.Name):$($_.Length):$($_.LastWriteTimeUtc.Ticks)" }) -join '|')
    if (-not $script:CopilotReadinessEvidenceIndex -or $script:CopilotReadinessEvidenceIndex.Signature -ne $signature) {
        $entries = foreach ($file in $files) {
            $keys = @()
            try {
                $first = Get-Content -LiteralPath $file.FullName -TotalCount 1 -ErrorAction Stop
                $keys = @(Get-CopilotReadinessCsvHeading -Line ([string]$first) | ForEach-Object { ConvertTo-CopilotReadinessColumnKey $_ })
            } catch {
                Write-Verbose "Could not read the first row of $($file.Name): $($_.Exception.Message)"
            }
            [pscustomobject]@{ File = $file; Keys = $keys }
        }
        $script:CopilotReadinessEvidenceIndex = [pscustomobject]@{ Signature = $signature; Entries = @($entries); Rows = @{} }
    }
    $index = $script:CopilotReadinessEvidenceIndex

    $patterns = @($rule.Patterns)
    $matching = @($index.Entries | Where-Object {
            $keys = $_.Keys
            -not ($patterns | Where-Object { $pattern = $_; -not ($keys | Where-Object { $_ -match $pattern }) })
        })
    if ($matching.Count -eq 0) {
        $result.Note = if ($files.Count) { "None of the $($files.Count) .csv file(s) in $folder is this report." } else { "There are no .csv files in $folder." }
        return $result
    }

    $chosen = $matching[0].File
    if (-not $index.Rows.ContainsKey($chosen.FullName)) {
        try {
            $index.Rows[$chosen.FullName] = @(Import-Csv -LiteralPath $chosen.FullName -ErrorAction Stop)
        } catch {
            $result.Note = "$($chosen.Name) looks like this report but could not be read: $($_.Exception.Message)"
            return $result
        }
    }
    $result.Found = $true
    $result.File = $chosen.Name
    $result.Rows = $index.Rows[$chosen.FullName]
    if ($matching.Count -gt 1) {
        $result.Note = "Used the newest of $($matching.Count) files of this kind. Not used: $((@($matching | Select-Object -Skip 1).File.Name) -join ', ')."
    }
    $result
}
