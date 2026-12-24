<#
.SYNOPSIS
Writes the three Word documents of a Copilot readiness assessment from a run's results.json.

.DESCRIPTION
Reads the results.json that Invoke-CopilotReadinessAssessment.ps1 wrote and writes up to three documents
beside it (or in the folder you name):

- "Copilot readiness - Executive summary.docx": counts per area, the top risks, what a person has to review,
  what the assessment could not see, and next steps. No fix steps.
- "Copilot readiness - Technical action list.docx": every check, area by area, with its status, severity,
  what was found and links to Microsoft's documentation. Landscape.
- "Copilot readiness - Implementation plan.docx": each point that needs action or review with what was
  found, what to do, links, and empty fields for an owner, the effort, a target date and notes.

Nothing is read from a tenant and nothing is sent anywhere: the documents are built from the file. Microsoft
Word is not needed to write them. The run script calls this script when it is given -WordReport; run it by
itself to make the documents again from an earlier run, for example with other branding.

The cover and colors come from an optional branding file, the same one the Secure Score documents use: JSON
with PreparedBy, CoverImage, CoverImageWidthInches and AccentColor.

.PARAMETER ResultsPath
The results.json of a run.

.PARAMETER OutputFolder
Where to write the documents. Default: the folder of the results file.

.PARAMETER Audience
Which documents to write: Executive, Technical, Implementation. Default: all three.

.PARAMETER BrandingFile
A JSON file with PreparedBy, CoverImage, CoverImageWidthInches and AccentColor. Optional.

.PARAMETER PreparedBy
Who prepared the report, for the cover. Wins over the branding file.

.PARAMETER PreparedFor
The organization the report is for, for the cover.

.PARAMETER CoverImage
A PNG or JPEG for the cover. Wins over the branding file.

.PARAMETER AccentColor
Color of the title and headings as six hexadecimal digits, for example 1F3864. Wins over the branding file.

.PARAMETER MaesterTestsPath
The folder of Maester's own tests. When given, the implementation plan prints the remediation steps of the
Maester test a check points to. The run script passes it when it can find the folder.

.PARAMETER PassThru
Returns the files that were written.

.PARAMETER Quiet
Prints nothing but warnings and errors.

.EXAMPLE
./Export-CopilotReadinessWord.ps1 -ResultsPath ./Output/20270104-093000/results.json -PreparedFor 'Contoso'

Writes the three documents into the run's folder.

.EXAMPLE
./Export-CopilotReadinessWord.ps1 -ResultsPath ./Output/20270104-093000/results.json -Audience Executive -BrandingFile ./branding.json

Writes only the executive summary, with the cover and colors of the branding file.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $ResultsPath,

    [string] $OutputFolder = '',

    [ValidateSet('Executive', 'Technical', 'Implementation')]
    [string[]] $Audience = @('Executive', 'Technical', 'Implementation'),

    [string] $BrandingFile = '',

    [string] $PreparedBy = '',

    [string] $PreparedFor = '',

    [string] $CoverImage = '',

    [string] $AccentColor = '',

    [string] $MaesterTestsPath = '',

    [switch] $PassThru,

    [switch] $Quiet
)

$ErrorActionPreference = 'Stop'

# The Word writer (a copy; see report/word-writer/README.md), then this repository's own layouts.
$writerFolder = Join-Path $PSScriptRoot 'report/word-writer'
foreach ($file in Get-ChildItem -LiteralPath $writerFolder -Filter '*.ps1' -File) { . $file.FullName }
. (Join-Path $PSScriptRoot 'report/CopilotWord.ps1')

if (-not (Test-Path -LiteralPath $ResultsPath -PathType Leaf)) { throw "The results file was not found: $ResultsPath" }
$resultsFile = Get-Item -LiteralPath $ResultsPath
if (-not $OutputFolder) { $OutputFolder = $resultsFile.DirectoryName }
if (-not (Test-Path -LiteralPath $OutputFolder -PathType Container)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }

$items = @(Get-CopilotWordItem -Row @(Get-Content -LiteralPath $resultsFile.FullName -Raw | ConvertFrom-Json))
if ($items.Count -eq 0) {
    Write-Warning 'The results file holds no result rows. No document is written.'
    return
}

# The run script names each run's folder for its date and time; otherwise use the file's date.
$runDate = if ($resultsFile.Directory.Name -match '^(\d{4})(\d{2})(\d{2})-\d{6}$') { "$($Matches[1])-$($Matches[2])-$($Matches[3])" } else { $resultsFile.LastWriteTime.ToString('yyyy-MM-dd') }
$branding = Get-CopilotWordBranding -BrandingFile $BrandingFile -PreparedBy $PreparedBy -CoverImage $CoverImage -AccentColor $AccentColor

$documents = [ordered]@{
    Executive      = @{ File = 'Copilot readiness - Executive summary.docx'; Subtitle = 'Executive summary'; Footer = 'Microsoft 365 Copilot readiness: executive summary'; Landscape = $false }
    Technical      = @{ File = 'Copilot readiness - Technical action list.docx'; Subtitle = 'Technical action list'; Footer = 'Microsoft 365 Copilot readiness: technical action list'; Landscape = $true }
    Implementation = @{ File = 'Copilot readiness - Implementation plan.docx'; Subtitle = 'Implementation plan'; Footer = 'Microsoft 365 Copilot readiness: implementation plan'; Landscape = $false }
}

foreach ($name in $documents.Keys) {
    if ($name -notin $Audience) { continue }
    $document = $documents[$name]
    $relationships = [System.Collections.Generic.List[string]]::new()
    $cover = Get-CopilotWordCover -Subtitle $document.Subtitle -PreparedBy $branding.PreparedBy -PreparedFor $PreparedFor -RunDate $runDate -ImageSize $branding.ImageSize -ImageWidthInches $branding.ImageWidthInches
    $body = Get-CopilotWordBody -Item $items -Audience $name -Relationship $relationships -Cover $cover -MaesterTestsPath $MaesterTestsPath
    $target = Join-Path -Path $OutputFolder -ChildPath $document.File
    $extension = if ($branding.ImageSize) { $branding.ImageSize.Extension } else { '' }
    $written = Export-MtWordDocument -Path $target -Body $body -Relationship $relationships -CoverImage $branding.ImageBytes -CoverImageExtension $extension -AccentColor $branding.AccentColor -FooterText $document.Footer -Landscape:$document.Landscape
    if (-not $Quiet) { Write-Host "         Wrote $($document.File)" }
    if ($PassThru) { Get-Item -LiteralPath $written }
}
