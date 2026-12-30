# The layouts of the three Copilot readiness Word documents.
#
# This file belongs to this repository. It builds on the Word writer in report/word-writer (a copy, never
# edited here) and reads the rows the run script writes to results.json. Dot-source the writer files first.

function ConvertTo-CopilotWordInline {
    <#
    .SYNOPSIS
        Turns one line of the pack's markdown into Word runs.

    .DESCRIPTION
        Links become real hyperlinks, bold text becomes bold, and code marks are dropped. Everything else is
        kept as written, including the ">" between the steps of a click path.

    .PARAMETER Text
        One line of markdown.

    .PARAMETER Relationship
        The list that collects the hyperlink relationships of the document.

    .PARAMETER Size
        Font size in half-points.

    .EXAMPLE
        ConvertTo-CopilotWordInline -Text 'Open **Billing** > **Licenses**.' -Relationship $relationships

        Returns the runs for that line.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Text,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [System.Collections.Generic.List[string]] $Relationship,

        [int] $Size = 19
    )

    if ([string]::IsNullOrEmpty($Text)) { return '' }
    $pattern = '\[(?<label>[^\]]+)\]\((?<url>https?://[^)\s]+)\)|\*\*(?<bold>.+?)\*\*|`(?<code>[^`]+)`'
    $xml = [System.Text.StringBuilder]::new()
    $position = 0
    foreach ($match in [regex]::Matches($Text, $pattern)) {
        if ($match.Index -gt $position) { [void]$xml.Append((Get-MtWordRun -Text $Text.Substring($position, $match.Index - $position) -Size $Size)) }
        if ($match.Groups['url'].Success) {
            [void]$xml.Append((Get-MtWordLink -Url $match.Groups['url'].Value -Text $match.Groups['label'].Value -Relationship $Relationship -Size $Size))
        } elseif ($match.Groups['bold'].Success) {
            [void]$xml.Append((Get-MtWordRun -Text $match.Groups['bold'].Value -Bold -Size $Size))
        } else {
            [void]$xml.Append((Get-MtWordRun -Text $match.Groups['code'].Value -Size $Size))
        }
        $position = $match.Index + $match.Length
    }
    if ($position -lt $Text.Length) { [void]$xml.Append((Get-MtWordRun -Text $Text.Substring($position) -Size $Size)) }
    return $xml.ToString()
}

function ConvertTo-CopilotWordClientText {
    <#
    .SYNOPSIS
        Rewrites a result of the pack so it reads as a finding for a client, with no word about the tooling.

    .DESCRIPTION
        The Word documents are handed to a client. A result of the pack can say which of Maester's tests
        produced it, how to connect a service or which file to read; none of that belongs in the documents.
        This keeps the facts and drops the rest: the "Result of Maester's own tests" line, the ID and result
        of the test (its title stays as a heading when a result holds more than one), and any sentence that
        names Maester, a command or a switch.

    .PARAMETER Markdown
        The markdown text of a result or a recommendation.

    .EXAMPLE
        ConvertTo-CopilotWordClientText -Markdown $row.Detail

        Returns the text with the facts only.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Markdown
    )

    if ([string]::IsNullOrWhiteSpace($Markdown)) { return '' }
    $header = '^\*\*[A-Za-z0-9.]+\*\*\s+\((?<title>.+)\):\s+\*\*[A-Za-z ]+\*\*\s*$'
    $lines = @($Markdown -split "\r?\n")
    $headerCount = @($lines | Where-Object { $_.Trim() -match $header }).Count
    $tooling = "Maester|maester|Connect-|-Service\b|-SkipConnect|-ExcludeTag|-Parameter\b|TestSettings|this pack\b|the pack\b"
    $kept = foreach ($rawLine in $lines) {
        $line = $rawLine
        if ($line.Trim() -match "^Result of Maester's own tests?:\s*$") { continue }
        if ($line.Trim() -match $header) {
            if ($headerCount -gt 1) { "**$($Matches['title'])**" }
            continue
        }
        $line = $line -replace "^To verify: this test could not run, because Maester's own tests? could not run\.", 'This point could not be assessed.'
        $line = $line -replace '^To verify: this test could not run\.', 'This point could not be assessed.'
        $line = $line -replace "Maester's own test did not run:\s*", 'Could not be assessed: '
        $line = $line -replace '^(?<lead>\s*[-*]\s+)[A-Za-z0-9.]+ was skipped:\s*', '${lead}'
        if ($line -match $tooling) {
            $sentences = @($line -split '(?<=[.!?])\s+' | Where-Object { $_ -notmatch $tooling })
            $line = ($sentences -join ' ')
            if ($line.Trim() -match '^[-*]?\s*$') { continue }
        }
        $line
    }
    return ($kept -join "`n")
}

function ConvertTo-CopilotWordBlock {
    <#
    .SYNOPSIS
        Turns a block of the pack's markdown into Word paragraphs.

    .DESCRIPTION
        One paragraph per line of text. Bullets become bullets, numbered steps keep their numbers, headings
        become bold lines. A markdown table is left out, because it does not fit a table
        cell. With a limit, the block stops after about that many characters and ends with "...".
        The documents go to a client, so they never name the run's own files.

    .PARAMETER Markdown
        The text, as the pack wrote it.

    .PARAMETER Relationship
        The list that collects the hyperlink relationships of the document.

    .PARAMETER Size
        Font size in half-points.

    .PARAMETER Limit
        Stop after about this many characters. Zero means no limit.

    .EXAMPLE
        ConvertTo-CopilotWordBlock -Markdown $row.Recommendation -Relationship $relationships

        Returns the paragraphs of a recommendation.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Markdown,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [System.Collections.Generic.List[string]] $Relationship,

        [int] $Size = 18,

        [int] $Limit = 0
    )

    $Markdown = ConvertTo-CopilotWordClientText -Markdown $Markdown
    if ([string]::IsNullOrWhiteSpace($Markdown)) { return '' }
    $xml = [System.Text.StringBuilder]::new()
    $used = 0
    $shortened = $false
    $inFence = $false
    foreach ($rawLine in ($Markdown -split "\r?\n")) {
        $line = $rawLine.Trim()
        if ($line -match '^```') { $inFence = -not $inFence; continue }
        if ($inFence -or -not $line) { continue }
        if ($line -match '^\|') { continue }
        if ($line -match '^<!--') { continue }
        $line = $line -replace '</?(br|b|i|p|ul|ol|li|div|span|details|summary)\b[^>]*>', ' '
        $line = ($line -replace '\s+', ' ').Trim()
        if (-not $line) { continue }
        if ($Limit -gt 0 -and $used -ge $Limit) { $shortened = $true; break }
        $used += $line.Length
        if ($line -match '^#{1,6}\s+(?<heading>.+)$') {
            [void]$xml.Append((Get-MtWordParagraph -Runs (Get-MtWordRun -Text $Matches['heading'] -Bold -Size $Size)))
        } elseif ($line -match '^[-*]\s+(?<item>.+)$') {
            [void]$xml.Append((Get-MtWordParagraph -Runs (ConvertTo-CopilotWordInline -Text $Matches['item'] -Relationship $Relationship -Size $Size) -Bullet))
        } else {
            [void]$xml.Append((Get-MtWordParagraph -Runs (ConvertTo-CopilotWordInline -Text $line -Relationship $Relationship -Size $Size)))
        }
    }
    if ($shortened) {
        [void]$xml.Append((Get-MtWordParagraph -Runs (Get-MtWordRun -Text '...' -Size $Size)))
    }
    return $xml.ToString()
}

function ConvertTo-CopilotWordPlainText {
    <#
    .SYNOPSIS
        Returns the opening of a block of the pack's markdown as one line of plain text.

    .DESCRIPTION
        For a short "what was found" in a summary table. Link addresses, bold marks and code marks are
        dropped; a line that is only a link, and any table, is left out; the ">" of a click path is kept.

    .PARAMETER Markdown
        The text, as the pack wrote it.

    .PARAMETER Limit
        The longest text to return.

    .EXAMPLE
        ConvertTo-CopilotWordPlainText -Markdown $row.Detail -Limit 220

        Returns the first 220 characters as plain text.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Markdown,

        [int] $Limit = 220
    )

    $Markdown = ConvertTo-CopilotWordClientText -Markdown $Markdown
    if ([string]::IsNullOrWhiteSpace($Markdown)) { return '' }
    $kept = foreach ($rawLine in ($Markdown -split "\r?\n")) {
        $line = $rawLine.Trim()
        if (-not $line -or $line -match '^(\||```|<!--)') { continue }
        if ($line -match '^\[[^\]]+\]\([^)]*\)\.?$') { continue }
        $line = $line -replace '\[([^\]]+)\]\([^)]*\)', '$1' -replace '\*\*(.+?)\*\*', '$1' -replace '`([^`]+)`', '$1'
        $line -replace '^#{1,6}\s+', '' -replace '^[-*]\s+', ''
    }
    $text = ((@($kept) -join ' ') -replace '\s+', ' ').Trim()
    if ($text.Length -gt $Limit) { $text = $text.Substring(0, $Limit).TrimEnd() + '...' }
    return $text
}

function Get-CopilotWordItem {
    <#
    .SYNOPSIS
        Reads the rows of results.json into the shape the documents use.

    .DESCRIPTION
        Works out the status a reader sees for each row:

        - Failed is "Action needed", Passed is "Meets requirement", Skipped is "Not assessed".
        - A row tagged Information that passed is "For information".
        - Investigate is "Needs review", except when its text starts "To verify: this test could not run":
          that row is "Not assessed".
        - A review row whose text starts "To verify: this test reads" (an exported report is missing) or
          "To verify: nothing to assess yet" (no Copilot license yet) is marked as a gap in the assessment:
          there is nothing to do in the tenant for it yet.

    .PARAMETER Row
        The rows of results.json.

    .EXAMPLE
        Get-CopilotWordItem -Row (Get-Content ./results.json -Raw | ConvertFrom-Json)

        Returns one object per result row.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]] $Row
    )

    $read = { param($InputObject, [string] $Name) if ($null -ne $InputObject -and $InputObject.PSObject.Properties[$Name]) { [string]$InputObject.$Name } else { '' } }
    $severityRank = @{ Critical = 0; High = 1; Medium = 2; Low = 3; Info = 4 }
    $order = @{ Failed = 0; Investigate = 1; Error = 2; Passed = 3; Skipped = 4; Information = 5 }

    foreach ($entry in $Row) {
        if (-not $entry) { continue }
        $result = & $read $entry 'Result'
        if (-not $result -or $result -eq 'NotRun') { continue }
        $tag = & $read $entry 'Tag'
        $detail = & $read $entry 'Detail'
        if (-not $detail) { $detail = & $read $entry 'ReasonDetail' }
        $status = if ($tag -match '(^|;\s*)Information(\s*;|$)' -and $result -eq 'Passed') { 'Information' } elseif ($order.ContainsKey($result)) { $result } else { 'Error' }
        $gap = ''
        if ($status -eq 'Investigate') {
            if ($detail -match '^To verify: this test could not run') { $status = 'Skipped'; $gap = 'CouldNotRun' }
            elseif ($detail -match '^To verify: this test reads') { $gap = 'Export' }
            elseif ($detail -match '^To verify: nothing to assess yet') { $gap = 'NoLicense' }
        } elseif ($status -in 'Skipped', 'Error') {
            $gap = 'CouldNotRun'
        }
        $severity = & $read $entry 'Severity'
        $links = foreach ($match in [regex]::Matches((& $read $entry 'Links'), '\[(?<label>[^\]]+)\]\((?<url>https?://[^)\s]+)\)')) {
            [pscustomobject]@{ Text = $match.Groups['label'].Value; Url = $match.Groups['url'].Value }
        }
        $area = & $read $entry 'Area'
        [pscustomobject]@{
            Id             = & $read $entry 'Id'
            Title          = & $read $entry 'Title'
            Area           = if ($area) { $area } else { 'Other' }
            Severity       = if ($severityRank.ContainsKey($severity)) { $severity } else { '' }
            Rank           = if ($severityRank.ContainsKey($severity)) { $severityRank[$severity] } else { 5 }
            Status         = $status
            Order          = $order[$status]
            Gap            = $gap
            How            = if ($tag -match '(^|;\s*)Manual(\s*;|$)') { 'By hand' } elseif ($tag -match '(^|;\s*)Evidence(\s*;|$)') { 'From an export' } else { 'Automatic' }
            Detail         = $detail
            Recommendation = & $read $entry 'Recommendation'
            Links          = @($links)
        }
    }
}

function Get-CopilotWordBranding {
    <#
    .SYNOPSIS
        Works out the cover and color settings of the documents.

    .DESCRIPTION
        Reads the same branding file the Secure Score documents use: JSON with PreparedBy, CoverImage,
        CoverImageWidthInches and AccentColor. A value given as a parameter wins over the file. A cover
        picture path that is not absolute is taken from the folder of the branding file.

    .PARAMETER BrandingFile
        Path of the branding file. Optional.

    .PARAMETER PreparedBy
        Who prepared the report. Empty means: take it from the branding file.

    .PARAMETER CoverImage
        Path of a PNG or JPEG for the cover. Empty means: take it from the branding file.

    .PARAMETER AccentColor
        Color of the title and headings, six hexadecimal digits. Empty means: take it from the branding file.

    .EXAMPLE
        Get-CopilotWordBranding -BrandingFile ./branding.json

        Returns PreparedBy, AccentColor, ImageBytes, ImageSize and ImageWidthInches.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [string] $BrandingFile = '',

        [string] $PreparedBy = '',

        [string] $CoverImage = '',

        [string] $AccentColor = ''
    )

    $file = $null
    $folder = ''
    if ($BrandingFile) {
        if (-not (Test-Path -LiteralPath $BrandingFile -PathType Leaf)) { throw "The branding file was not found: $BrandingFile" }
        $path = (Resolve-Path -LiteralPath $BrandingFile).ProviderPath
        $folder = Split-Path -Path $path -Parent
        $file = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
    }
    $read = { param([string] $Name) if ($null -ne $file -and $file.PSObject.Properties[$Name]) { $file.$Name } }

    if (-not $PreparedBy) { $PreparedBy = [string](& $read 'PreparedBy') }
    if (-not $AccentColor) { $AccentColor = [string](& $read 'AccentColor') }
    if ($AccentColor -notmatch '^[0-9A-Fa-f]{6}$') { $AccentColor = '1F3864' }
    $width = 6.5
    $configured = & $read 'CoverImageWidthInches'
    if ($configured -and [double]$configured -gt 0 -and [double]$configured -le 9) { $width = [double]$configured }

    $imagePath = $CoverImage
    if (-not $imagePath -and (& $read 'CoverImage')) {
        $imagePath = [string](& $read 'CoverImage')
        if (-not [System.IO.Path]::IsPathRooted($imagePath)) { $imagePath = Join-Path -Path $folder -ChildPath $imagePath }
    }
    $bytes = $null
    $size = $null
    if ($imagePath) {
        if (-not (Test-Path -LiteralPath $imagePath -PathType Leaf)) { throw "The cover picture was not found: $imagePath" }
        $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $imagePath).ProviderPath)
        $size = Get-MtWordImageSize -Bytes $bytes
        if ($size.Width -le 0) {
            Write-Warning 'The cover picture is not a PNG or JPEG and is left out.'
            $bytes = $null
            $size = $null
        }
    }

    [pscustomobject]@{
        PreparedBy       = $PreparedBy
        AccentColor      = $AccentColor
        ImageBytes       = $bytes
        ImageSize        = $size
        ImageWidthInches = $width
    }
}

function Get-CopilotWordCover {
    <#
    .SYNOPSIS
        Returns the cover page of a Copilot readiness document.

    .DESCRIPTION
        The optional cover picture, the title, the name of the document, who prepared it and for whom, the
        day of the run, and a page break. The picture is the part Export-MtWordDocument stores as rIdCover.

    .PARAMETER Subtitle
        The name of the document, for example "Executive summary".

    .PARAMETER PreparedBy
        Who prepared the report.

    .PARAMETER PreparedFor
        The organization the report is for.

    .PARAMETER RunDate
        The day of the run.

    .PARAMETER ImageSize
        The size of the cover picture, from Get-MtWordImageSize, when there is one.

    .PARAMETER ImageWidthInches
        The width of the cover picture on the page.

    .EXAMPLE
        Get-CopilotWordCover -Subtitle 'Executive summary' -PreparedFor 'Contoso'

        Returns the cover page.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $Subtitle,

        [string] $PreparedBy = '',

        [string] $PreparedFor = '',

        [string] $RunDate = '',

        [object] $ImageSize,

        [double] $ImageWidthInches = 6.5
    )

    $xml = [System.Text.StringBuilder]::new()
    if ($ImageSize -and $ImageSize.Width -gt 0 -and $ImageSize.Height -gt 0) {
        $cx = [long]($ImageWidthInches * 914400)
        $cy = [long]($cx * $ImageSize.Height / $ImageSize.Width)
        $a = 'http://schemas.openxmlformats.org/drawingml/2006/main'
        $pic = 'http://schemas.openxmlformats.org/drawingml/2006/picture'
        [void]$xml.Append("<w:p><w:pPr><w:spacing w:after=`"300`"/><w:jc w:val=`"center`"/></w:pPr><w:r><w:drawing><wp:inline distT=`"0`" distB=`"0`" distL=`"0`" distR=`"0`"><wp:extent cx=`"$cx`" cy=`"$cy`"/><wp:docPr id=`"1`" name=`"Cover picture`" descr=`"Cover picture`"/><a:graphic xmlns:a=`"$a`"><a:graphicData uri=`"$pic`"><pic:pic xmlns:pic=`"$pic`"><pic:nvPicPr><pic:cNvPr id=`"1`" name=`"Cover picture`"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed=`"rIdCover`"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x=`"0`" y=`"0`"/><a:ext cx=`"$cx`" cy=`"$cy`"/></a:xfrm><a:prstGeom prst=`"rect`"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>")
    }
    [void]$xml.Append((Get-MtWordParagraph -Text 'Microsoft 365 Copilot readiness' -Style Title))
    [void]$xml.Append((Get-MtWordParagraph -Text $Subtitle -Style Subtitle))
    $prepared = if ($PreparedBy -and $PreparedFor) { "Prepared by $PreparedBy for $PreparedFor" } elseif ($PreparedBy) { "Prepared by $PreparedBy" } elseif ($PreparedFor) { "Prepared for $PreparedFor" } else { '' }
    if ($prepared) { [void]$xml.Append((Get-MtWordParagraph -Runs (Get-MtWordRun -Text $prepared -Size 24))) }
    if ($RunDate) { [void]$xml.Append((Get-MtWordParagraph -Runs (Get-MtWordRun -Text "Assessment run of $RunDate" -Size 22 -Color '595959'))) }
    [void]$xml.Append((Get-MtWordParagraph -PageBreak))
    return $xml.ToString()
}

function Get-CopilotWordRemediation {
    <#
    .SYNOPSIS
        Returns the remediation steps of one of Maester's own tests, when its guide can be found.

    .DESCRIPTION
        Many checks of the pack run one of Maester's tests and say "See the remediation steps of Maester's
        test MT.1234." This looks for Test.<ID>.md under the folder given and returns the lines of its
        "Remediation action" section. It returns nothing when the folder or the section is not there.

    .PARAMETER Id
        The ID of Maester's test, for example MT.1172.

    .PARAMETER TestsPath
        The folder that holds Maester's tests.

    .EXAMPLE
        Get-CopilotWordRemediation -Id MT.1172 -TestsPath ./maester/tests

        Returns the lines under "Remediation action" of Test.MT.1172.md.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory)]
        [string] $Id,

        [string] $TestsPath = ''
    )

    if (-not $TestsPath -or -not (Test-Path -LiteralPath $TestsPath -PathType Container)) { return }
    $guide = Get-ChildItem -LiteralPath $TestsPath -Filter "Test.$($Id.Trim()).md" -File -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $guide) { return }
    $lines = [System.Collections.Generic.List[string]]::new()
    $inside = $false
    foreach ($line in Get-Content -LiteralPath $guide.FullName -Encoding utf8) {
        if ($line -match '^#{2,5}\s*Remediation action') { $inside = $true; continue }
        if (-not $inside) { continue }
        if ($line -match '^#{1,6}\s' -or $line -match '^\s*<!--') { break }
        if (-not [string]::IsNullOrWhiteSpace($line)) { $lines.Add($line.TrimEnd()) }
    }
    $lines.ToArray()
}

function Get-CopilotWordBody {
    <#
    .SYNOPSIS
        Builds the content of one of the three Copilot readiness documents.

    .DESCRIPTION
        Executive: the counts per area, the top risks, what a person has to review, what the assessment
        could not see and the next steps. No fix steps.

        Technical: every check, area by area, with its ID, status, severity, what was found and links to
        Microsoft's documentation.

        Implementation: each point that needs action and each point a person has to review, with what was
        found, what to do, links, and empty fields for an owner, the effort, a target date and notes. A
        last table lists what is still needed to complete the assessment.

    .PARAMETER Item
        The rows, from Get-CopilotWordItem.

    .PARAMETER Audience
        Executive, Technical or Implementation.

    .PARAMETER Relationship
        The list that collects the hyperlink relationships of the document.

    .PARAMETER Cover
        The cover page, from Get-CopilotWordCover.

    .PARAMETER MaesterTestsPath
        The folder of Maester's own tests, to print their remediation steps in the implementation plan.

    .EXAMPLE
        Get-CopilotWordBody -Item $items -Audience Executive -Relationship $relationships -Cover $cover

        Returns the body of the executive summary.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]] $Item,

        [Parameter(Mandatory)]
        [ValidateSet('Executive', 'Technical', 'Implementation')]
        [string] $Audience,

        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [System.Collections.Generic.List[string]] $Relationship,

        [string] $Cover = '',

        [string] $MaesterTestsPath = ''
    )

    if ($Item.Count -eq 0) { return '' }
    $cell = { param([string] $Text, [switch] $Bold, [string] $Color = '', [int] $Size = 19) Get-MtWordParagraph -Runs (Get-MtWordRun -Text $Text -Bold:$Bold -Color $Color -Size $Size) }
    $dot = [string][char]0x25CF
    $label = @{
        Failed      = @{ Text = 'Action needed'; Color = 'C00000' }
        Investigate = @{ Text = 'Needs review'; Color = 'C55A11' }
        Error       = @{ Text = 'Could not run'; Color = '7F7F7F' }
        Passed      = @{ Text = 'Meets requirement'; Color = '2E7D32' }
        Skipped     = @{ Text = 'Not assessed'; Color = '7F7F7F' }
        Information = @{ Text = 'For information'; Color = '' }
    }
    $areaOrder = @('Licensing and prerequisites', 'Identity and access', 'Device, app, and network readiness', 'Data security and governance', 'Copilot administration and agents', 'Adoption and operating model')
    $areas = @($areaOrder | Where-Object { $_ -in $Item.Area }) + @($Item.Area | Sort-Object -Unique | Where-Object { $_ -notin $areaOrder })
    $count = { param($set, [string] $key) @($set | Where-Object { $_.Status -eq $key }).Count }
    $severityText = { param($entry) if ($entry.Severity) { $entry.Severity } else { 'Not rated' } }
    $statusCell = {
        param($entry, [switch] $WithHow)
        $look = $label[$entry.Status]
        $runs = if ($look.Color) { (Get-MtWordRun -Text $dot -Color $look.Color -Size 24) + (Get-MtWordRun -Text " $($look.Text)" -Size 19) } else { Get-MtWordRun -Text $look.Text -Size 19 }
        $xml = Get-MtWordParagraph -Runs $runs
        if ($WithHow) { $xml += Get-MtWordParagraph -Runs (Get-MtWordRun -Text $entry.How -Size 16 -Color '595959') }
        $xml
    }
    $legend = Get-MtWordParagraph -Runs ((Get-MtWordRun -Text $dot -Color $label.Failed.Color -Size 24) + (Get-MtWordRun -Text ' Action needed: the setting or state does not meet what Copilot readiness asks for.   ') + (Get-MtWordRun -Text $dot -Color $label.Investigate.Color -Size 24) + (Get-MtWordRun -Text ' Needs review: a person has to look, or an exported report was missing.   ') + (Get-MtWordRun -Text $dot -Color $label.Passed.Color -Size 24) + (Get-MtWordRun -Text ' Meets requirement.   ') + (Get-MtWordRun -Text $dot -Color $label.Skipped.Color -Size 24) + (Get-MtWordRun -Text ' Not assessed: the check could not run here, for the reason given.'))

    $action = & $count $Item 'Failed'
    $review = & $count $Item 'Investigate'
    $meets = & $count $Item 'Passed'
    $notAssessed = (& $count $Item 'Skipped') + (& $count $Item 'Error')
    $toDo = @($Item | Where-Object { $_.Status -eq 'Failed' } | Sort-Object -Property Rank, Id)
    $toReview = @($Item | Where-Object { $_.Status -eq 'Investigate' -and -not $_.Gap } | Sort-Object -Property Rank, Id)
    $gaps = @($Item | Where-Object { $_.Gap } | Sort-Object -Property Id)

    $areaTable = {
        $rows = [System.Collections.Generic.List[object]]::new()
        foreach ($area in $areas) {
            $set = @($Item | Where-Object { $_.Area -eq $area })
            $rows.Add(@((& $cell $area -Bold), [string](& $count $set 'Failed'), [string](& $count $set 'Investigate'), [string](& $count $set 'Passed'), [string]((& $count $set 'Skipped') + (& $count $set 'Error'))))
        }
        Get-MtWordTable -Header 'Area', 'Action needed', 'Needs review', 'Meets requirement', 'Not assessed' -Row $rows.ToArray() -Width 3760, 1400, 1400, 1400, 1400
    }

    $xml = [System.Text.StringBuilder]::new()
    [void]$xml.Append($Cover)

    if ($Audience -eq 'Executive') {
        [void]$xml.Append((Get-MtWordParagraph -Text 'At a glance' -Style Heading1))
        [void]$xml.Append((Get-MtWordParagraph -Runs (Get-MtWordRun -Text "The assessment looked at $($Item.Count) points: $action need action, $review need a person to review them, $meets meet the requirement and $notAssessed could not be assessed in this run." -Size 24)))
        [void]$xml.Append((& $areaTable))
        [void]$xml.Append($legend)

        [void]$xml.Append((Get-MtWordParagraph -Text 'Top risks' -Style Heading1))
        $top = @($toDo | Where-Object { $_.Rank -le 1 })
        if ($top.Count -eq 0) { $top = $toDo }
        $top = @($top | Select-Object -First 10)
        if ($top.Count -eq 0) {
            [void]$xml.Append((Get-MtWordParagraph -Text 'No point needs action in this run.'))
        } else {
            [void]$xml.Append((Get-MtWordParagraph -Text 'The points that need action, highest severity first. What to do for each is in the implementation plan.'))
            $rows = [System.Collections.Generic.List[object]]::new()
            foreach ($entry in $top) {
                $rows.Add(@((& $cell $entry.Title), (& $cell (& $severityText $entry)), (& $cell $entry.Area -Size 18), (& $cell (ConvertTo-CopilotWordPlainText -Markdown $entry.Detail -Limit 240) -Size 18)))
            }
            [void]$xml.Append((Get-MtWordTable -Header 'What was checked', 'Severity', 'Area', 'What was found' -Row $rows.ToArray() -Width 2500, 1000, 1900, 3960))
            if ($toDo.Count -gt $top.Count) {
                [void]$xml.Append((Get-MtWordParagraph -Text "$($toDo.Count - $top.Count) more points need action. The technical action list has all of them." -Style Note))
            }
        }

        [void]$xml.Append((Get-MtWordParagraph -Text 'What a person needs to review' -Style Heading1))
        $byHand = @($toReview | Where-Object { $_.How -eq 'By hand' }).Count
        $other = $toReview.Count - $byHand
        if ($toReview.Count -eq 0) {
            [void]$xml.Append((Get-MtWordParagraph -Text 'Nothing is waiting for a review in this run.'))
        } else {
            $rows = [System.Collections.Generic.List[object]]::new()
            if ($byHand -gt 0) { $rows.Add(@((& $cell 'Checked by hand'), [string]$byHand, (& $cell 'A setting or practice that cannot be read automatically. The implementation plan says where to look and what to look for.' -Size 18))) }
            if ($other -gt 0) { $rows.Add(@((& $cell 'To look into'), [string]$other, (& $cell 'The assessment read a value that is neither clearly fine nor clearly a problem. Someone who knows the organization should judge it.' -Size 18))) }
            [void]$xml.Append((Get-MtWordTable -Header 'Kind', 'Points', 'What it means' -Row $rows.ToArray() -Width 2200, 1000, 6160))
        }

        [void]$xml.Append((Get-MtWordParagraph -Text 'What this assessment could not see' -Style Heading1))
        if ($gaps.Count -eq 0) {
            [void]$xml.Append((Get-MtWordParagraph -Text 'Every point could be assessed in this run.'))
        } else {
            [void]$xml.Append((Get-MtWordParagraph -Text 'These points are open questions, not findings. Until they are closed, the picture above is incomplete.'))
            $rows = [System.Collections.Generic.List[object]]::new()
            $kinds = @(
                @{ Key = 'CouldNotRun'; Name = 'Could not run'; Means = 'A service was not connected, the account lacked a role, or a license for the protection is missing. Connect the service or grant the role and run again.' }
                @{ Key = 'Export'; Name = 'Exported report missing'; Means = 'The check reads a report that an administrator exports from a Microsoft admin center. Export it, place it in the evidence folder and run again.' }
                @{ Key = 'NoLicense'; Name = 'No Copilot license yet'; Means = 'There is nothing to measure until Microsoft 365 Copilot licenses are bought and assigned. Run again after that.' }
            )
            foreach ($kind in $kinds) {
                $number = @($gaps | Where-Object { $_.Gap -eq $kind.Key }).Count
                if ($number -gt 0) { $rows.Add(@((& $cell $kind.Name), [string]$number, (& $cell $kind.Means -Size 18))) }
            }
            [void]$xml.Append((Get-MtWordTable -Header 'Reason', 'Points', 'What it takes' -Row $rows.ToArray() -Width 2200, 1000, 6160))
        }

        [void]$xml.Append((Get-MtWordParagraph -Text 'Suggested next steps' -Style Heading1))
        $step = 0
        if ($toDo.Count -gt 0) { $step++; [void]$xml.Append((Get-MtWordParagraph -Text "$step. Name an owner and a target date for each of the $($toDo.Count) points that need action. The implementation plan has a place for both.")) }
        if ($toReview.Count -gt 0) { $step++; [void]$xml.Append((Get-MtWordParagraph -Text "$step. Have the $($toReview.Count) review points looked at by the people who know those settings.")) }
        if ($gaps.Count -gt 0) { $step++; [void]$xml.Append((Get-MtWordParagraph -Text "$step. Close the $($gaps.Count) open questions so the assessment is complete, then run it again.")) }
        $step++
        [void]$xml.Append((Get-MtWordParagraph -Text "$step. Run the assessment again after changes, to confirm them."))

        [void]$xml.Append((Get-MtWordParagraph -Text 'About this document' -Style Heading1))
        [void]$xml.Append((Get-MtWordParagraph -Text 'The assessment reads settings and reports of the Microsoft 365 tenant and changes nothing. It checks what Microsoft and common practice name as preparation for Microsoft 365 Copilot: licensing, identity, devices and network, data security, Copilot administration, and adoption.'))
        [void]$xml.Append((Get-MtWordParagraph -Text 'Two more documents belong to this one. The technical action list shows every check with what was found. The implementation plan says what to do for each point that needs action or review.'))
    }

    if ($Audience -eq 'Technical') {
        [void]$xml.Append((Get-MtWordParagraph -Text 'Summary' -Style Heading1))
        [void]$xml.Append((Get-MtWordParagraph -Text "The assessment looked at $($Item.Count) points: $action need action, $review need a person to review them, $meets meet the requirement and $notAssessed could not be assessed in this run."))
        [void]$xml.Append((& $areaTable))
        [void]$xml.Append($legend)

        foreach ($area in $areas) {
            $set = @($Item | Where-Object { $_.Area -eq $area } | Sort-Object -Property Order, Rank, Id)
            [void]$xml.Append((Get-MtWordParagraph -Text $area -Style Heading1))
            [void]$xml.Append((Get-MtWordParagraph -Runs (Get-MtWordRun -Text "$(& $count $set 'Failed') need action, $(& $count $set 'Investigate') need review, $(& $count $set 'Passed') meet the requirement, $((& $count $set 'Skipped') + (& $count $set 'Error')) not assessed." -Color '595959') -KeepNext))
            $rows = [System.Collections.Generic.List[object]]::new()
            foreach ($entry in $set) {
                $found = ConvertTo-CopilotWordBlock -Markdown $entry.Detail -Relationship $Relationship -Size 18 -Limit 700
                if (-not $found) { $found = & $cell 'No detail was recorded.' -Size 18 }
                $more = ''
                foreach ($link in $entry.Links) { $more += Get-MtWordParagraph -Runs (Get-MtWordLink -Url $link.Url -Text $link.Text -Relationship $Relationship -Size 17) }
                $rows.Add(@((& $cell ($entry.Id -replace '^MP\.', '') -Size 16), (& $cell $entry.Title), (& $statusCell $entry -WithHow), (& $cell (& $severityText $entry) -Size 18), $found, $more))
            }
            [void]$xml.Append((Get-MtWordTable -Header 'ID', 'What was checked', 'Status', 'Severity', 'What was found', 'Read more' -Row $rows.ToArray() -Width 1500, 2300, 1650, 1000, 4010, 2500))
        }
    }

    if ($Audience -eq 'Implementation') {
        [void]$xml.Append((Get-MtWordParagraph -Text 'How to use this plan' -Style Heading1))
        [void]$xml.Append((Get-MtWordParagraph -Text "This plan lists the $($toDo.Count) points that need action, highest severity first, then the $($toReview.Count) points a person has to review. Each has what was found, what to do, and links to Microsoft's documentation."))
        [void]$xml.Append((Get-MtWordParagraph -Text 'Owner, effort, target date and notes are left empty for the people doing the work. Fill them in here or copy the points into your own tracker.'))
        [void]$xml.Append((Get-MtWordParagraph -Text 'Test a change with a small group before applying it to everyone, and run the assessment again afterward to confirm it.'))

        $number = 0
        foreach ($group in @(@{ Title = 'To do'; Set = $toDo; What = 'What to do' }, @{ Title = 'To review'; Set = $toReview; What = 'What to check' })) {
            if ($group.Set.Count -eq 0) { continue }
            [void]$xml.Append((Get-MtWordParagraph -Text $group.Title -Style Heading1))
            foreach ($entry in $group.Set) {
                $number++
                [void]$xml.Append((Get-MtWordParagraph -Text "$number. $($entry.Title)" -Style Heading3 -KeepNext))
                $found = ConvertTo-CopilotWordBlock -Markdown $entry.Detail -Relationship $Relationship -Size 18 -Limit 900
                if (-not $found) { $found = & $cell 'No detail was recorded.' -Size 18 }
                $advice = ConvertTo-CopilotWordBlock -Markdown $entry.Recommendation -Relationship $Relationship -Size 18
                if (-not $advice) { $advice = & $cell 'See "What was found".' -Size 18 }
                # A check that runs one of Maester's tests points to that test's steps; print them when its guide is at hand.
                foreach ($match in [regex]::Matches($entry.Recommendation, "Maester's test (?<id>[A-Za-z0-9.]+?)\.(\s|$)")) {
                    $steps = @(Get-CopilotWordRemediation -Id $match.Groups['id'].Value -TestsPath $MaesterTestsPath | Select-Object -First 14)
                    if ($steps.Count -eq 0) { continue }
                    $advice += Get-MtWordParagraph -Runs (Get-MtWordRun -Text 'Steps:' -Bold -Size 18)
                    $advice += ConvertTo-CopilotWordBlock -Markdown ($steps -join "`n") -Relationship $Relationship -Size 18
                }
                $more = ''
                foreach ($link in $entry.Links) { $more += Get-MtWordParagraph -Runs (Get-MtWordLink -Url $link.Url -Text $link.Text -Relationship $Relationship -Size 18) }
                if (-not $more) { $more = & $cell '' }
                $rows = [System.Collections.Generic.List[object]]::new()
                $rows.Add(@((& $cell 'Check' -Bold -Size 18), (& $cell "$($entry.Id)   |   $($entry.Area)   |   Severity: $(& $severityText $entry)" -Size 18)))
                $rows.Add(@((& $cell 'What was found' -Bold -Size 18), $found))
                $rows.Add(@((& $cell $group.What -Bold -Size 18), $advice))
                $rows.Add(@((& $cell 'Read more' -Bold -Size 18), $more))
                foreach ($field in 'Owner', 'Effort', 'Target date', 'Notes') { $rows.Add(@((& $cell $field -Bold -Size 18), '')) }
                [void]$xml.Append((Get-MtWordTable -Row $rows.ToArray() -Width 1700, 7660 -FirstColumnFill 'F2F2F2'))
            }
        }
        if ($number -eq 0) { [void]$xml.Append((Get-MtWordParagraph -Text 'No point needs action or review in this run.')) }

        if ($gaps.Count -gt 0) {
            [void]$xml.Append((Get-MtWordParagraph -Text 'To complete the assessment' -Style Heading1))
            [void]$xml.Append((Get-MtWordParagraph -Text 'These points could not be judged in this run. They are not findings. Supply what is missing and run the assessment again.'))
            $rows = [System.Collections.Generic.List[object]]::new()
            foreach ($entry in $gaps) {
                $rows.Add(@((& $cell ($entry.Id -replace '^MP\.', '') -Size 16), (& $cell $entry.Title -Size 18), (& $cell (ConvertTo-CopilotWordPlainText -Markdown $entry.Detail -Limit 330) -Size 18)))
            }
            [void]$xml.Append((Get-MtWordTable -Header 'ID', 'What was checked', 'What is missing' -Row $rows.ToArray() -Width 1500, 2800, 5060))
        }
    }

    return $xml.ToString()
}
