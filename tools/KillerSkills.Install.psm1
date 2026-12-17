# Install helpers for install.ps1: discover and check skills, resolve agent
# targets, create and remove links, and reconcile each target folder.
# Runs on Windows PowerShell 5.1 and PowerShell 7+.

Set-StrictMode -Version 2.0

Import-Module (Join-Path $PSScriptRoot 'KillerSkills.Naming.psm1') -Force

$script:Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$script:RecordFile = '.killer-skills.json'
$script:MarkerFile = '.killer-skills'

function Test-IsWindows {
    return ([Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT)
}

# ---------------------------------------------------------------- discovery

function Get-RepoSkills {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Root)

    $rootFull = [IO.Path]::GetFullPath($Root).TrimEnd('\', '/')
    $skills = @()
    foreach ($folder in @(Get-TopSkillFolders -Root $rootFull)) {
        $fm = Get-SkillFrontmatter -Path (Join-Path $folder 'SKILL.md')
        $upstream = $null
        if ($fm.Metadata.ContainsKey('ks-upstream-name')) { $upstream = $fm.Metadata['ks-upstream-name'] }
        $rel = $folder.Substring($rootFull.Length).TrimStart('\', '/') -replace '\\', '/'
        $name = $fm.Name
        if (-not $name) { $name = Split-Path $folder -Leaf }
        $skills += [pscustomobject]@{
            Name         = $name
            Folder       = Split-Path $folder -Leaf
            Path         = $folder
            RelPath      = $rel
            Description  = $fm.Description
            HasName      = [bool]$fm.Name
            UpstreamName = $upstream
            Metadata     = $fm.Metadata
            Problems     = @()
        }
    }
    return @($skills | Sort-Object -Property @{ Expression = { $_.Name } })
}

function Test-RepoSkills {
    [CmdletBinding()]
    param([AllowEmptyCollection()][object[]]$Skills)

    $fatal = @()
    $valid = @()
    $skipped = @()
    $byName = @{}
    foreach ($s in $Skills) {
        if (-not $byName.ContainsKey($s.Name)) { $byName[$s.Name] = @() }
        $byName[$s.Name] += $s
    }
    foreach ($n in ($byName.Keys | Sort-Object)) {
        if ($byName[$n].Count -gt 1) {
            $fatal += "duplicate name '$n': " + ((@($byName[$n] | ForEach-Object { $_.RelPath })) -join ', ')
        }
    }
    foreach ($s in $Skills) {
        $problems = @()
        if (-not $s.HasName) { $problems += 'missing name' }
        elseif ($s.Name -cne $s.Folder) { $problems += "name '$($s.Name)' does not match folder '$($s.Folder)'" }
        if ($s.Name -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { $problems += "name '$($s.Name)' must be lowercase letters, digits and single hyphens" }
        if ($s.Name.Length -gt 64) { $problems += 'name longer than 64' }
        if (-not $s.Description) { $problems += 'missing description' }
        elseif ($s.Description.Length -gt 1024) { $problems += "description is $($s.Description.Length) characters, over 1024" }
        $s.Problems = $problems
        if ($problems.Count -gt 0) { $skipped += $s } else { $valid += $s }
    }
    return [pscustomobject]@{ Fatal = $fatal; Skipped = $skipped; Valid = $valid }
}

# ---------------------------------------------------------------- targets

function Get-DefaultHome {
    return [Environment]::GetFolderPath('UserProfile')
}

function Expand-HomePath([string]$Path, [string]$HomeDir) {
    $p = $Path
    if ($p -eq '~') { $p = $HomeDir }
    elseif ($p.StartsWith('~/') -or $p.StartsWith('~\')) { $p = Join-Path $HomeDir $p.Substring(2) }
    return [IO.Path]::GetFullPath($p)
}

function Get-JsonProperty($Object, [string]$Name) {
    if ($null -eq $Object) { return $null }
    $prop = $Object.PSObject.Properties[$Name]
    if ($null -eq $prop) { return $null }
    return $prop.Value
}

function Test-DetectSign($Sign, [string]$HomeDir) {
    $dir = Get-JsonProperty $Sign 'dir'
    if ($dir) {
        if (Test-Path -LiteralPath (Expand-HomePath $dir $HomeDir) -PathType Container) { return "dir $dir" }
        return $null
    }
    $cmd = Get-JsonProperty $Sign 'command'
    if ($cmd) {
        if (Get-Command $cmd -CommandType Application -ErrorAction SilentlyContinue) { return "command $cmd" }
        return $null
    }
    $glob = Get-JsonProperty $Sign 'glob'
    if ($glob) {
        $full = Expand-HomePath $glob $HomeDir
        $parent = Split-Path $full -Parent
        $leaf = Split-Path $full -Leaf
        if ((Test-Path -LiteralPath $parent -PathType Container) -and
            @(Get-ChildItem -LiteralPath $parent -Filter $leaf -Force -ErrorAction SilentlyContinue).Count -gt 0) {
            return "glob $glob"
        }
        return $null
    }
    return $null
}

function Resolve-Targets {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$ConfigPath,
        [string]$LocalPath,
        [string]$HomeDir,
        [string]$Only
    )
    if (-not $HomeDir) { $HomeDir = Get-DefaultHome }
    $config = Get-Content -Raw -Encoding UTF8 -LiteralPath $ConfigPath | ConvertFrom-Json
    $local = $null
    if ($LocalPath -and (Test-Path -LiteralPath $LocalPath -PathType Leaf)) {
        $local = Get-Content -Raw -Encoding UTF8 -LiteralPath $LocalPath | ConvertFrom-Json
    }

    $names = @($config.targets.PSObject.Properties | ForEach-Object { $_.Name })
    if ($Only -and ($names -notcontains $Only)) {
        throw "unknown target '$Only'. Known: $($names -join ', ')"
    }

    $result = @()
    foreach ($name in $names) {
        $base = $config.targets.$name
        $over = Get-JsonProperty (Get-JsonProperty $local 'targets') $name

        $path = Get-JsonProperty $base 'path'
        $mode = Get-JsonProperty $base 'mode'
        $state = Get-JsonProperty $base 'state'
        if (Get-JsonProperty $over 'path') { $path = Get-JsonProperty $over 'path' }
        if (Get-JsonProperty $over 'mode') { $mode = Get-JsonProperty $over 'mode' }
        if (Get-JsonProperty $over 'state') { $state = Get-JsonProperty $over 'state' }
        if (-not $mode) { $mode = 'link' }
        if (-not $state) { $state = 'auto' }
        if (@('link', 'copy') -notcontains $mode) { throw "target '$name': mode must be link or copy, not '$mode'" }
        if (@('auto', 'on', 'off') -notcontains $state) { throw "target '$name': state must be auto, on or off, not '$state'" }

        $detectedBy = $null
        foreach ($sign in @(Get-JsonProperty $base 'detect')) {
            if ($null -eq $sign) { continue }
            $hit = Test-DetectSign $sign $HomeDir
            if ($hit) { $detectedBy = $hit; break }
        }

        $skip = @()
        $skip += @(Get-JsonProperty (Get-JsonProperty $config 'skip') $name | Where-Object { $_ })
        $skip += @(Get-JsonProperty (Get-JsonProperty $local 'skip') $name | Where-Object { $_ })

        $active = ($state -eq 'on') -or ($state -eq 'auto' -and [bool]$detectedBy)
        if ($Only) { $active = ($name -eq $Only) }

        $result += [pscustomobject]@{
            Name       = $name
            Path       = Expand-HomePath $path $HomeDir
            Mode       = $mode
            State      = $state
            Detected   = [bool]$detectedBy
            DetectedBy = $detectedBy
            Active     = $active
            Skip       = $skip
        }
    }
    return $result
}

# ---------------------------------------------------------------- links

function Get-LinkItem([string]$Path) {
    return Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
}

function Get-SkillLinkTarget {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Path)
    $item = Get-LinkItem $Path
    if ($null -eq $item) { return $null }
    if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $null }
    $linkType = $null
    if ($item.PSObject.Properties['LinkType']) { $linkType = $item.LinkType }
    if (@('Junction', 'SymbolicLink') -notcontains $linkType) { return $null }
    $target = @($item.Target)[0]
    if (-not $target) { return $null }
    if (-not [IO.Path]::IsPathRooted($target)) { $target = Join-Path (Split-Path $item.FullName -Parent) $target }
    return [IO.Path]::GetFullPath($target).TrimEnd('\', '/')
}

function New-SkillLink {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Target
    )
    if ((Test-Path -LiteralPath $Path) -or $null -ne (Get-LinkItem $Path)) { throw "already exists: $Path" }
    $type = 'SymbolicLink'
    if (Test-IsWindows) { $type = 'Junction' }
    New-Item -ItemType $type -Path $Path -Target $Target -Force:$false | Out-Null
}

function Remove-SkillLink {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Path)
    if ($null -eq (Get-SkillLinkTarget -Path $Path)) { throw "not a link: $Path" }
    # Remove the link entry only. A recursive delete could follow it into the repo.
    if (Test-IsWindows) { [IO.Directory]::Delete($Path, $false) }
    else { [IO.File]::Delete($Path) }
}

Export-ModuleMember -Function Get-RepoSkills, Test-RepoSkills, Resolve-Targets, Get-DefaultHome, Get-SkillLinkTarget, New-SkillLink, Remove-SkillLink
