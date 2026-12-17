# Naming helpers shared by pull.ps1 and install.ps1.
# Runs on Windows PowerShell 5.1 and PowerShell 7+.

Set-StrictMode -Version 2.0

$script:Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$script:FrontmatterPattern = '(?s)\A\uFEFF?---[ \t]*\r?\n(.*?)\r?\n---[ \t]*(?=\r?\n|\z)'

function Read-TextFile([string]$Path) {
    $text = [IO.File]::ReadAllText($Path)
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) { $text = $text.Substring(1) }
    return $text
}

function Write-TextFile([string]$Path, [string]$Text) {
    [IO.File]::WriteAllText($Path, $Text, $script:Utf8NoBom)
}

function ConvertFrom-YamlScalar([string]$Value) {
    $v = $Value.Trim()
    if ($v.Length -ge 2 -and $v.StartsWith('"') -and $v.EndsWith('"')) {
        return ($v.Substring(1, $v.Length - 2) -replace '\\"', '"' -replace '\\\\', '\')
    }
    if ($v.Length -ge 2 -and $v.StartsWith("'") -and $v.EndsWith("'")) {
        return ($v.Substring(1, $v.Length - 2) -replace "''", "'")
    }
    # A plain scalar ends at " #" (a comment).
    $hash = $v.IndexOf(' #')
    if ($hash -ge 0) { $v = $v.Substring(0, $hash).TrimEnd() }
    return $v
}

function ConvertTo-YamlScalar([string]$Value) {
    if ($Value -match '(:\s|\s#|^[\s!&*?|>''"%@`{}\[\],#-]|\s$|:$)') {
        return '"' + ($Value -replace '\\', '\\' -replace '"', '\"') + '"'
    }
    return $Value
}

function Get-TopSkillFolders {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$Root,
        [switch]$IncludeRoot
    )
    $rootFull = [IO.Path]::GetFullPath($Root).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    if ($IncludeRoot -and (Test-Path -LiteralPath (Join-Path $rootFull 'SKILL.md') -PathType Leaf)) {
        return , @($rootFull)
    }
    $found = New-Object System.Collections.Generic.List[string]
    $stack = New-Object System.Collections.Generic.Stack[string]
    $stack.Push($rootFull)
    while ($stack.Count -gt 0) {
        $dir = $stack.Pop()
        foreach ($child in @(Get-ChildItem -LiteralPath $dir -Directory -Force -ErrorAction SilentlyContinue)) {
            if ($child.Name.StartsWith('.')) { continue }
            # Never walk into links: an installed skills folder may point back here.
            if ($child.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
            if (Test-Path -LiteralPath (Join-Path $child.FullName 'SKILL.md') -PathType Leaf) {
                $found.Add($child.FullName)
            }
            else {
                $stack.Push($child.FullName)
            }
        }
    }
    $arr = $found.ToArray()
    [Array]::Sort($arr, [StringComparer]::Ordinal)
    return , $arr
}

function Get-SkillFrontmatter {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Path)

    $result = @{ Name = $null; Description = $null; Metadata = @{}; Raw = $null }
    $text = Read-TextFile $Path
    $m = [regex]::Match($text, $script:FrontmatterPattern)
    if (-not $m.Success) { return $result }
    $raw = $m.Groups[1].Value
    $result.Raw = $raw
    $lines = $raw -split '\r?\n'

    $i = 0
    while ($i -lt $lines.Count) {
        $line = $lines[$i]
        $km = [regex]::Match($line, '^([A-Za-z0-9_.-]+):(?:\s+(.*?))?\s*$')
        if (-not $km.Success) { $i++; continue }
        $key = $km.Groups[1].Value
        $value = $km.Groups[2].Value

        # Indented lines that follow belong to this key.
        $block = New-Object System.Collections.Generic.List[string]
        $j = $i + 1
        while ($j -lt $lines.Count -and ($lines[$j] -match '^\s' -or $lines[$j] -eq '')) {
            $block.Add($lines[$j]); $j++
        }
        while ($block.Count -gt 0 -and $block[$block.Count - 1].Trim() -eq '') { $block.RemoveAt($block.Count - 1) }

        if ($key -eq 'metadata') {
            foreach ($b in $block) {
                $mm = [regex]::Match($b, '^\s+([A-Za-z0-9_.-]+):(?:\s+(.*?))?\s*$')
                if ($mm.Success) { $result.Metadata[$mm.Groups[1].Value] = ConvertFrom-YamlScalar $mm.Groups[2].Value }
            }
        }
        elseif ($key -eq 'name' -or $key -eq 'description') {
            $val = $null
            if ($value -match '^[|>][-+]?$') {
                $indent = $null
                $parts = New-Object System.Collections.Generic.List[string]
                foreach ($b in $block) {
                    if ($b.Trim() -eq '') { $parts.Add(''); continue }
                    $lead = $b.Length - $b.TrimStart().Length
                    if ($null -eq $indent -or $lead -lt $indent) { $indent = $lead }
                }
                foreach ($b in $block) {
                    if ($b.Trim() -eq '') { continue }
                    $parts.Add($b.Substring([Math]::Min($indent, $b.Length)))
                }
                $clean = @($parts | Where-Object { $_ -ne '' })
                if ($value.StartsWith('|')) { $val = ($clean -join "`n") } else { $val = ($clean -join ' ') }
            }
            else {
                $val = ConvertFrom-YamlScalar $value
                if ($block.Count -gt 0) {
                    # A plain scalar continued on indented lines folds with spaces.
                    $val = (@($val) + @($block | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })) -join ' '
                }
            }
            if ($key -eq 'name') { $result.Name = $val } else { $result.Description = $val }
        }
        $i = $j
    }
    return $result
}

function Get-LabeledName {
    [CmdletBinding()]
    param(
        [AllowEmptyString()][string]$Label,
        [Parameter(Mandatory = $true)][string]$UpstreamName
    )
    if (-not $Label) { return $UpstreamName }
    $words = '-' + $UpstreamName + '-'
    if ($words.Contains('-' + $Label + '-')) { return $UpstreamName }
    return "$Label-$UpstreamName"
}

function Edit-Frontmatter([string]$Path, [scriptblock]$Edit) {
    $text = Read-TextFile $Path
    $m = [regex]::Match($text, $script:FrontmatterPattern)
    if (-not $m.Success) { throw "no frontmatter in $Path" }
    $nl = "`n"
    if ($m.Groups[1].Value.Contains("`r`n")) { $nl = "`r`n" }
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($l in ($m.Groups[1].Value -split '\r?\n')) { $lines.Add($l) }
    & $Edit $lines
    $group = $m.Groups[1]
    $newText = $text.Substring(0, $group.Index) + ($lines.ToArray() -join $nl) + $text.Substring($group.Index + $group.Length)
    if ($newText -ne $text) { Write-TextFile $Path $newText }
}

function Set-SkillName {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Name
    )
    Edit-Frontmatter $Path {
        param($lines)
        for ($k = 0; $k -lt $lines.Count; $k++) {
            if ($lines[$k] -match '^name:') { $lines[$k] = "name: $Name"; return }
        }
        $lines.Insert(0, "name: $Name")
    }
}

function Set-SkillProvenance {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$UpstreamName,
        [Parameter(Mandatory = $true)][string]$Commit
    )
    $pairs = @(
        @('ks-source', $Source),
        @('ks-upstream-name', $UpstreamName),
        @('ks-commit', $Commit),
        @('ks-via', 'killer-skills')
    )
    Edit-Frontmatter $Path {
        param($lines)
        $meta = -1
        for ($k = 0; $k -lt $lines.Count; $k++) {
            if ($lines[$k] -match '^metadata:\s*$') { $meta = $k; break }
        }
        if ($meta -lt 0) {
            $lines.Add('metadata:')
            foreach ($p in $pairs) { $lines.Add('  ' + $p[0] + ': ' + (ConvertTo-YamlScalar $p[1])) }
            return
        }
        # Drop our earlier keys from the block, then insert fresh ones after "metadata:".
        $k = $meta + 1
        $indent = '  '
        $sawIndent = $false
        while ($k -lt $lines.Count -and ($lines[$k] -match '^\s' -or $lines[$k] -eq '')) {
            if (-not $sawIndent -and $lines[$k] -match '^(\s+)\S') { $indent = $Matches[1]; $sawIndent = $true }
            if ($lines[$k] -match '^\s+ks-(source|upstream-name|commit|via):') { $lines.RemoveAt($k) } else { $k++ }
        }
        $at = $meta + 1
        foreach ($p in $pairs) {
            $lines.Insert($at, $indent + $p[0] + ': ' + (ConvertTo-YamlScalar $p[1]))
            $at++
        }
    }
}

function Update-SiblingReferences {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$Root,
        [Parameter(Mandatory = $true)][hashtable]$Map
    )
    $pairs = @($Map.GetEnumerator() | Where-Object { $_.Key -ne $_.Value } | Sort-Object { $_.Key.Length } -Descending)
    if ($pairs.Count -eq 0) { return 0 }
    $changed = 0
    foreach ($file in @(Get-ChildItem -LiteralPath $Root -Recurse -File -Filter '*.md' -ErrorAction SilentlyContinue)) {
        $text = Read-TextFile $file.FullName
        $new = $text
        foreach ($p in $pairs) {
            $up = [regex]::Escape([string]$p.Key)
            $final = [string]$p.Value
            # ../up/ ../../up/ and ../up) at the end of a link
            $new = [regex]::Replace($new, '(?<=\.\./)' + $up + '(?=[/)\s`''"]|$)', $final.Replace('$', '$$'))
            # /up used as an invocation
            $new = [regex]::Replace($new, '(?m)(?<=^|[\s(`])/' + $up + '(?![\w/-])', ('/' + $final).Replace('$', '$$'))
            # `up` as an exact backticked name
            $new = $new.Replace('`' + [string]$p.Key + '`', '`' + $final + '`')
            # parent: up in frontmatter
            $new = [regex]::Replace($new, '(?m)^(parent:\s*)' + $up + '(\s*)$', '${1}' + $final.Replace('$', '$$') + '${2}')
        }
        if ($new -ne $text) {
            Write-TextFile $file.FullName $new
            $changed++
        }
    }
    return $changed
}

Export-ModuleMember -Function Get-TopSkillFolders, Get-SkillFrontmatter, Get-LabeledName, Set-SkillName, Set-SkillProvenance, Update-SiblingReferences
