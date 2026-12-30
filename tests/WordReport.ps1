<#
.SYNOPSIS
Checks the Word writer copy and builds the three Copilot readiness documents from made-up results.

.DESCRIPTION
No tenant is contacted and Maester is not needed.

1. Every file in report/word-writer must match the hash recorded in its SOURCE.json. Those files are a copy
   from the Maester fork and are never edited in this repository.
2. Export-CopilotReadinessWord.ps1 writes the three documents from tests/data/word-sample-results.json
   (made-up Contoso findings). Each must be a ZIP package whose document part is well-formed XML, hold the
   text expected of it, keep the ">" of a click path, carry real hyperlinks, and name no folder under a
   user profile.

.EXAMPLE
./tests/WordReport.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Path $PSScriptRoot -Parent
$failures = [System.Collections.Generic.List[string]]::new()
function Assert-That {
    param([bool] $Condition, [string] $Message)
    if ($Condition) { Write-Host "  ok    $Message" } else { Write-Host "  FAIL  $Message" -ForegroundColor Red; $failures.Add($Message) }
}

Write-Host 'Word writer copy'
$writer = Join-Path $root 'report/word-writer'
$source = Get-Content -LiteralPath (Join-Path $writer 'SOURCE.json') -Raw | ConvertFrom-Json
$recorded = @($source.Files.PSObject.Properties)
Assert-That ($recorded.Count -eq 7) 'SOURCE.json records seven files'
Assert-That ("$($source.Commit)" -match '^[0-9a-f]{40}$') 'SOURCE.json names the source commit'
foreach ($entry in $recorded) {
    $path = Join-Path $writer $entry.Name
    $hash = if (Test-Path -LiteralPath $path -PathType Leaf) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant() } else { 'missing' }
    Assert-That ($hash -eq "$($entry.Value)") "$($entry.Name) matches its recorded hash"
}
$extra = @(Get-ChildItem -LiteralPath $writer -Filter '*.ps1' -File | Where-Object { $_.Name -notin $recorded.Name })
Assert-That ($extra.Count -eq 0) 'no script in the writer folder is missing from SOURCE.json'

Write-Host 'The three documents'
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("copilot-word-" + [guid]::NewGuid().ToString('N'))
$run = Join-Path $work '20270104-093000'
New-Item -Path $run -ItemType Directory -Force | Out-Null
try {
    Copy-Item -LiteralPath (Join-Path $root 'tests/data/word-sample-results.json') -Destination (Join-Path $run 'results.json')
    $files = @(& (Join-Path $root 'Export-CopilotReadinessWord.ps1') -ResultsPath (Join-Path $run 'results.json') -PreparedFor 'Contoso' -PreparedBy 'Fabrikam Consulting' -Quiet -PassThru)
    Assert-That ($files.Count -eq 3) 'three documents are written'

    Add-Type -AssemblyName System.IO.Compression -ErrorAction SilentlyContinue
    Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction SilentlyContinue
    $text = @{}
    foreach ($name in 'Executive summary', 'Technical action list', 'Implementation plan') {
        $path = Join-Path $run "Copilot readiness - $name.docx"
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Assert-That $false "$name exists"; continue }
        $zip = [System.IO.Compression.ZipFile]::OpenRead($path)
        try {
            $parts = @{}
            foreach ($entry in $zip.Entries) {
                $reader = [System.IO.StreamReader]::new($entry.Open())
                try { $parts[$entry.FullName] = $reader.ReadToEnd() } finally { $reader.Dispose() }
            }
        } finally { $zip.Dispose() }
        $wellFormed = $true
        try { [void][xml]$parts['word/document.xml']; [void][xml]$parts['word/_rels/document.xml.rels'] } catch { $wellFormed = $false }
        Assert-That $wellFormed "${name}: the document part and its relationships are well-formed XML"
        $plain = [System.Net.WebUtility]::HtmlDecode(($parts['word/document.xml'] -replace '<[^>]+>', ' ')) -replace '\s+', ' '
        $text[$name] = $plain
        Assert-That ($plain -match 'Prepared by Fabrikam Consulting for Contoso') "${name}: the cover names who it is for"
        Assert-That ($plain -match 'Assessment run of 2027-01-04') "${name}: the cover takes the date from the run folder"
        Assert-That ($plain -notmatch '(?i)[a-z]:\\Users\\|/home/|/Users/') "${name}: no folder under a user profile"
        $links = [regex]::Matches($parts['word/document.xml'], 'r:id="(rIdLink\d+)"') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
        $missing = @($links | Where-Object { $parts['word/_rels/document.xml.rels'] -notmatch "Id=`"$_`"" })
        Assert-That ($missing.Count -eq 0) "${name}: every hyperlink has its relationship"
        if ($name -ne 'Executive summary') { Assert-That (@($links).Count -gt 0) "${name}: links are real hyperlinks" }
    }

    $executive = "$($text['Executive summary'])"; $technical = "$($text['Technical action list'])"; $plan = "$($text['Implementation plan'])"
    Assert-That ($executive -match '61 points: 10 need action') 'Executive: the counts are those of the sample'
    Assert-That ($executive -match 'Top risks' -and $executive -match 'Multifactor authentication is required for all users') 'Executive: lists the top risks'
    Assert-That ($executive -match 'SharePoint admin center > Policies > Sharing') 'Executive: the ">" of a click path is kept'
    Assert-That ($executive -cnotmatch 'Target date|Read more') 'Executive: holds no fix steps'
    Assert-That ($executive -match 'Exported report missing') 'Executive: says what could not be seen'
    Assert-That ($technical -match 'COPILOT\.1001' -and $technical -match 'COPILOT\.6006') 'Technical: every check is listed by ID'
    Assert-That ($technical -match 'Reports > Usage > Microsoft Copilot') 'Technical: the ">" of a click path is kept'
    Assert-That ($technical -match 'From an export' -and $technical -match 'By hand') 'Technical: says how each point was assessed'
    Assert-That ($plan -match 'To do' -and $plan -match 'To review' -and $plan -match 'To complete the assessment') 'Plan: has its three parts'
    Assert-That ($plan -match 'What to do' -and $plan -match 'Target date' -and $plan -match 'Owner') 'Plan: each point has what to do and fields to fill in'
    Assert-That ($plan -match 'Policies > Sharing') 'Plan: the ">" of a click path is kept'
    foreach ($name in 'Executive summary', 'Technical action list', 'Implementation plan') {
        Assert-That ("$($text[$name])" -notmatch "Maester|Connect-|results\.csv|results\.json|-Service\b|was skipped:") "${name}: says nothing about the tooling or the run's files"
    }
    Assert-That ($plan -match 'No Conditional Access policy requires') 'Plan: the finding itself is kept'
}
finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) { throw "Word report: $($failures.Count) check(s) failed." }
Write-Host 'Word report: every check passed.'
