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
    One object: Found, Kind, Title, Folder (shortened for display, never the full path), File (name only), Rows, Note, Portal, Link.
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
        # Shortened for display: result text must not show the user name or folder layout of the PC that ran it.
        Folder = Hide-CopilotReadinessLocalPath -Path $folder
        File   = $null
        Rows   = @()
        Note   = $null
        Portal = $rule.Portal
        Link   = $rule.Link
    }

    if (-not (Test-Path -LiteralPath $folder -PathType Container)) {
        $result.Note = "The evidence folder does not exist: $($result.Folder)"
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
        $result.Note = if ($files.Count) { "None of the $($files.Count) .csv file(s) in $($result.Folder) is this report." } else { "There are no .csv files in $($result.Folder)." }
        return $result
    }

    # Read the matching files, newest first, until one is this kind. A kind with a variant (the same
    # report for SharePoint or for OneDrive, for example) is told apart by the values in one column.
    $usable = [System.Collections.Generic.List[object]]::new()
    $empty = 0
    foreach ($entry in $matching) {
        $path = $entry.File.FullName
        if (-not $index.Rows.ContainsKey($path)) {
            try {
                $index.Rows[$path] = @(Import-Csv -LiteralPath $path -ErrorAction Stop)
            } catch {
                Write-Verbose "$($entry.File.Name) could not be read: $($_.Exception.Message)"
                $index.Rows[$path] = $null
            }
        }
        if ($null -eq $index.Rows[$path]) { continue }
        if ($rule.VariantColumn) {
            $sample = @($index.Rows[$path] | Select-Object -First 200)
            # A file with no rows cannot be told apart from the other variant, so it is used for neither.
            if ($sample.Count -eq 0) { $empty++; continue }
            $hits = @($sample | Where-Object { [string](Get-CopilotReadinessEvidenceValue -Row $_ -Pattern $rule.VariantColumn) -match $rule.VariantValue }).Count
            $isVariant = if ($rule.VariantRule -eq 'Any') { $hits -gt 0 } else { $sample.Count -gt 0 -and $hits -gt ($sample.Count / 2) }
            if ($isVariant -ne [bool]$rule.VariantExpected) { continue }
        }
        $usable.Add($entry.File)
    }
    if ($usable.Count -eq 0) {
        $result.Note = "No .csv file in $($result.Folder) is this report. $($matching.Count) file(s) have its columns but are a different variant of it, or could not be read."
        if ($empty) { $result.Note += " $empty of them have no rows, so they cannot be told apart from the report's other variant." }
        return $result
    }
    $chosen = $usable[0]
    $matching = @($usable | ForEach-Object { [pscustomobject]@{ File = $_ } })
    $result.Found = $true
    $result.File = $chosen.Name
    $result.Rows = $index.Rows[$chosen.FullName]
    if ($matching.Count -gt 1) {
        $result.Note = "Used the newest of $($matching.Count) files of this kind. Not used: $((@($matching | Select-Object -Skip 1).File.Name) -join ', ')."
    }
    $result
}
