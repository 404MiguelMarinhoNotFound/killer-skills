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
    # Windows PowerShell 5.1 (.NET Framework) throws "Illegal characters in path" for
    # wildcards in GetFullPath, while PowerShell 7 accepts them. Refuse them everywhere,
    # so a caller that passes a pattern fails in every test run, not only on 5.1.
    if ($Path.IndexOfAny([char[]]@('*', '?')) -ge 0) { throw "Expand-HomePath got a wildcard pattern: $Path" }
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
        # Only the folder part is a path; the last part is a pattern for -Filter.
        $cut = $glob.LastIndexOfAny([char[]]@('/', '\'))
        if ($cut -lt 0) { return $null }
        $parent = Expand-HomePath $glob.Substring(0, $cut) $HomeDir
        $leaf = $glob.Substring($cut + 1)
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

# ---------------------------------------------------------------- record

function Read-InstallRecord {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$TargetPath)
    $file = Join-Path $TargetPath $script:RecordFile
    $result = [pscustomobject]@{ Ok = $true; Exists = $false; Repo = $null; Skills = @{}; Warning = $null }
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return $result }
    $result.Exists = $true
    try {
        $data = Get-Content -Raw -Encoding UTF8 -LiteralPath $file | ConvertFrom-Json -ErrorAction Stop
        if ($null -eq $data -or $null -eq $data.PSObject.Properties['skills']) { throw 'no skills' }
        $result.Repo = [string](Get-JsonProperty $data 'repo')
        $repoFull = $null
        if ($result.Repo -and [IO.Path]::IsPathRooted($result.Repo)) { $repoFull = [IO.Path]::GetFullPath($result.Repo).TrimEnd('\', '/') }
        if (-not $repoFull -or $repoFull -eq ([IO.Path]::GetPathRoot($repoFull)).TrimEnd('\', '/')) {
            throw "repo '$($result.Repo)' is not a usable folder"
        }
        foreach ($p in @($data.skills.PSObject.Properties)) {
            if ($p.Name -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { throw "invalid skill name '$($p.Name)'" }
            $result.Skills[$p.Name] = @{
                mode   = [string](Get-JsonProperty $p.Value 'mode')
                source = [string](Get-JsonProperty $p.Value 'source')
                hash   = Get-JsonProperty $p.Value 'hash'
            }
        }
    }
    catch {
        $result.Ok = $false
        $result.Skills = @{}
        $result.Warning = "record unreadable: $file ($($_.Exception.Message))"
    }
    return $result
}

function Write-InstallRecord {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [Parameter(Mandatory = $true)][string]$Repo,
        [Parameter(Mandatory = $true)][hashtable]$Skills
    )
    $sorted = [ordered]@{}
    foreach ($k in ($Skills.Keys | Sort-Object)) {
        $v = $Skills[$k]
        $sorted[$k] = [ordered]@{ mode = $v.mode; source = $v.source; hash = $v.hash }
    }
    $doc = [ordered]@{ version = 1; repo = $Repo; skills = $sorted }
    $json = ($doc | ConvertTo-Json -Depth 6) -replace "`r`n", "`n"
    [IO.File]::WriteAllText((Join-Path $TargetPath $script:RecordFile), $json + "`n", $script:Utf8NoBom)
}

function Get-SkillHash {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Path)
    $base = [IO.Path]::GetFullPath($Path).TrimEnd('\', '/')
    $files = @(Get-ChildItem -LiteralPath $base -Recurse -File -Force | Where-Object { $_.Name -ne $script:MarkerFile })
    $rels = @($files | ForEach-Object { $_.FullName.Substring($base.Length).TrimStart('\', '/') -replace '\\', '/' })
    [Array]::Sort($rels, [StringComparer]::Ordinal)
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        foreach ($rel in $rels) {
            $name = [Text.Encoding]::UTF8.GetBytes($rel)
            $null = $sha.TransformBlock($name, 0, $name.Length, $null, 0)
            $zero = [byte[]]@(0)
            $null = $sha.TransformBlock($zero, 0, 1, $null, 0)
            $bytes = [IO.File]::ReadAllBytes((Join-Path $base $rel))
            $null = $sha.TransformBlock($bytes, 0, $bytes.Length, $null, 0)
        }
        $null = $sha.TransformFinalBlock([byte[]]@(), 0, 0)
        return (($sha.Hash | ForEach-Object { $_.ToString('x2') }) -join '')
    }
    finally { $sha.Dispose() }
}

# ---------------------------------------------------------------- sync

function Test-PathUnder([string]$Path, [string]$Root) {
    if (-not $Path -or -not $Root) { return $false }
    $p = [IO.Path]::GetFullPath($Path).TrimEnd('\', '/')
    $r = [IO.Path]::GetFullPath($Root).TrimEnd('\', '/')
    $cmp = [StringComparison]::Ordinal
    if (Test-IsWindows) { $cmp = [StringComparison]::OrdinalIgnoreCase }
    return ($p.Equals($r, $cmp) -or $p.StartsWith($r + [IO.Path]::DirectorySeparatorChar, $cmp) -or $p.StartsWith($r + '/', $cmp))
}

function Test-PathTaken([string]$Path) {
    return ((Test-Path -LiteralPath $Path) -or $null -ne (Get-LinkItem $Path))
}

function New-Action([string]$Kind, [string]$Name, $Target, [string]$Path, [string]$Source, [string]$Reason) {
    return [pscustomobject]@{ Kind = $Kind; Name = $Name; Target = $Target.Name; Path = $Path; Source = $Source; Reason = $Reason }
}

# What we own in a target: what the record lists, plus anything we can recognize
# (a link into the repo, or a folder carrying our marker), so a lost or broken
# record never orphans an install.
function Get-OwnedSkills($Target, [string]$RepoRoot, $Record) {
    $owned = @{}
    foreach ($k in $Record.Skills.Keys) { $owned[$k] = $Record.Skills[$k] }
    if (-not (Test-Path -LiteralPath $Target.Path -PathType Container)) { return $owned }
    foreach ($item in @(Get-ChildItem -LiteralPath $Target.Path -Force -ErrorAction SilentlyContinue)) {
        if ($item.Name.StartsWith('.')) { continue }
        if ($owned.ContainsKey($item.Name)) { continue }
        $lt = Get-SkillLinkTarget -Path $item.FullName
        if ($lt) {
            if ((Test-PathUnder $lt $RepoRoot) -or (Test-PathUnder $lt $Record.Repo)) {
                $owned[$item.Name] = @{ mode = 'link'; source = $lt; hash = $null }
            }
            continue
        }
        $marker = Join-Path $item.FullName $script:MarkerFile
        if ($item.PSIsContainer -and (Test-Path -LiteralPath $marker -PathType Leaf)) {
            $rel = ([IO.File]::ReadAllText($marker)).Trim()
            $owned[$item.Name] = @{ mode = 'copy'; source = (Join-Path $RepoRoot $rel); hash = $null }
        }
    }
    return $owned
}

# Is the entry on disk still what we installed? A record alone is not proof: the
# user may have replaced our link or copy with their own folder.
function Test-IsOurs([string]$Path, $Rec, [string]$RepoRoot, $Record) {
    if ($Rec.mode -eq 'link') {
        $lt = Get-SkillLinkTarget -Path $Path
        if (-not $lt) { return $false }
        return ((Test-PathUnder $lt $RepoRoot) -or (Test-PathUnder $lt $Record.Repo) -or ($Rec.source -and (Test-PathUnder $lt $Rec.source)))
    }
    if ($null -ne (Get-SkillLinkTarget -Path $Path)) { return $false }
    return ((Test-Path -LiteralPath $Path -PathType Container) -and (Test-Path -LiteralPath (Join-Path $Path $script:MarkerFile) -PathType Leaf))
}

function Get-SyncPlan {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]$Target,
        [AllowEmptyCollection()][object[]]$Skills = @(),
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [switch]$Adopt,
        [switch]$Uninstall
    )
    $RepoRoot = [IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')
    $record = Read-InstallRecord -TargetPath $Target.Path
    $plan = @()
    if (-not $record.Ok) { $plan += New-Action 'note' '' $Target '' '' $record.Warning }

    $desired = @{}
    if (-not $Uninstall) {
        foreach ($s in $Skills) {
            if (@($Target.Skip) -contains $s.Name) { continue }
            $desired[$s.Name] = $s
        }
    }
    $owned = Get-OwnedSkills $Target $RepoRoot $record

    $names = @(@($desired.Keys) + @($owned.Keys) | Sort-Object -Unique)
    foreach ($name in $names) {
        $path = Join-Path $Target.Path $name
        $want = $desired.ContainsKey($name)
        $have = $owned.ContainsKey($name)
        $taken = Test-PathTaken $path
        $source = $null
        if ($want) { $source = $desired[$name].Path }

        if ($want -and -not $have) {
            if (-not $taken) { $plan += New-Action 'add' $name $Target $path $source '' }
            elseif ($Adopt) { $plan += New-Action 'adopt' $name $Target $path $source 'existing folder backed up' }
            else { $plan += New-Action 'conflict' $name $Target $path $source 'exists, not installed by killer-skills' }
            continue
        }

        $rec = $owned[$name]
        if ($taken -and -not (Test-IsOurs $path $rec $RepoRoot $record)) {
            $plan += New-Action 'forget' $name $Target $path $null 'replaced by something else; left in place and no longer tracked'
            if ($want) {
                if ($Adopt) { $plan += New-Action 'adopt' $name $Target $path $source 'existing folder backed up' }
                else { $plan += New-Action 'conflict' $name $Target $path $source 'exists, not installed by killer-skills' }
            }
            continue
        }
        $linkTarget = $null
        if ($taken) { $linkTarget = Get-SkillLinkTarget -Path $path }
        $isLink = [bool]$linkTarget -or ($taken -and $null -ne (Get-LinkItem $path) -and ((Get-LinkItem $path).Attributes -band [IO.FileAttributes]::ReparsePoint))
        $editedCopy = $false
        if ($taken -and -not $isLink -and $rec.mode -eq 'copy') {
            $installedHash = Get-SkillHash -Path $path
            $editedCopy = (-not $rec.hash) -or ($installedHash -ne $rec.hash)
            if ($editedCopy -and $want -and -not $rec.hash -and $installedHash -eq (Get-SkillHash -Path $source)) { $editedCopy = $false }
        }

        if (-not $want) {
            if ($editedCopy) { $plan += New-Action 'backup-remove' $name $Target $path $null 'edited by hand' }
            else { $plan += New-Action 'remove' $name $Target $path $null '' }
            continue
        }

        # owned and desired
        if (-not $taken) { $plan += New-Action 'add' $name $Target $path $source 'missing'; continue }
        if ($rec.mode -ne $Target.Mode) {
            if ($editedCopy) { $plan += New-Action 'backup-remove' $name $Target $path $null 'edited by hand' }
            else { $plan += New-Action 'remove' $name $Target $path $null "mode changed to $($Target.Mode)" }
            $plan += New-Action 'add' $name $Target $path $source "mode changed to $($Target.Mode)"
            continue
        }
        if ($Target.Mode -eq 'link') {
            if (-not $isLink) {
                $plan += New-Action 'conflict' $name $Target $path $source 'exists, not installed by killer-skills'
            }
            elseif ($linkTarget -and (Test-PathUnder $linkTarget $source) -and (Test-PathUnder $source $linkTarget)) {
                $plan += New-Action 'keep' $name $Target $path $source ''
            }
            else { $plan += New-Action 'relink' $name $Target $path $source '' }
            continue
        }
        # copy mode
        if ($editedCopy) {
            $plan += New-Action 'backup-remove' $name $Target $path $null 'edited by hand'
            $plan += New-Action 'add' $name $Target $path $source 'edited by hand'
        }
        elseif ($rec.hash -ne (Get-SkillHash -Path $source)) { $plan += New-Action 'update' $name $Target $path $source '' }
        else { $plan += New-Action 'keep' $name $Target $path $source '' }
    }
    return $plan
}

function Install-OneSkill($Target, [string]$Path, [string]$Source, [string]$RepoRoot, [hashtable]$Skills, [string]$Name) {
    if ($Target.Mode -eq 'link') {
        New-SkillLink -Path $Path -Target $Source
        $Skills[$Name] = @{ mode = 'link'; source = $Source; hash = $null }
    }
    else {
        Copy-Item -LiteralPath $Source -Destination $Path -Recurse -Force
        $rel = $Source.Substring($RepoRoot.Length).TrimStart('\', '/') -replace '\\', '/'
        [IO.File]::WriteAllText((Join-Path $Path $script:MarkerFile), $rel + "`n", $script:Utf8NoBom)
        $Skills[$Name] = @{ mode = 'copy'; source = $Source; hash = (Get-SkillHash -Path $Source) }
    }
}

function Remove-OwnedEntry([string]$Path) {
    if ($null -ne (Get-SkillLinkTarget -Path $Path)) { Remove-SkillLink -Path $Path; return }
    $item = Get-LinkItem $Path
    if ($null -eq $item) { return }
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "refusing to delete an unrecognized link: $Path" }
    Remove-Item -LiteralPath $Path -Recurse -Force
}

function Move-ToBackup([string]$Path, [string]$BackupRoot, [string]$Name, [string]$RepoRoot) {
    # Our own link has nothing to back up. Anything else (a folder, a file, someone
    # else's link) is moved as it is: moving a link moves the link, not its target.
    $lt = Get-SkillLinkTarget -Path $Path
    if ($lt -and (Test-PathUnder $lt $RepoRoot)) { Remove-SkillLink -Path $Path; return $false }
    if (-not (Test-Path -LiteralPath $BackupRoot)) { New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null }
    Move-Item -LiteralPath $Path -Destination (Join-Path $BackupRoot $Name)
    return $true
}

function Invoke-SyncPlan {
    [CmdletBinding()]
    param(
        [AllowEmptyCollection()][object[]]$Plan = @(),
        [Parameter(Mandatory = $true)]$Target,
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [switch]$WhatIf
    )
    $RepoRoot = [IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')
    $counts = [pscustomobject]@{ Added = 0; Updated = 0; Removed = 0; Conflicts = 0; BackedUp = 0 }
    $order = @('forget', 'backup-remove', 'remove', 'relink', 'update', 'adopt', 'add')
    foreach ($a in $Plan) {
        switch ($a.Kind) {
            'add' { $counts.Added++ }
            'adopt' { $counts.Added++; $counts.BackedUp++ }
            'update' { $counts.Updated++ }
            'relink' { $counts.Updated++ }
            'remove' { $counts.Removed++ }
            'backup-remove' { $counts.Removed++; $counts.BackedUp++ }
            'conflict' { $counts.Conflicts++ }
        }
    }
    if ($WhatIf) { return $counts }

    $todo = @($Plan | Where-Object { $order -contains $_.Kind })
    if ($todo.Count -eq 0 -and (Read-InstallRecord -TargetPath $Target.Path).Exists) { return $counts }
    if (-not (Test-Path -LiteralPath $Target.Path)) { New-Item -ItemType Directory -Path $Target.Path -Force | Out-Null }

    $record = Read-InstallRecord -TargetPath $Target.Path
    $skills = @{}
    foreach ($k in $record.Skills.Keys) { $skills[$k] = $record.Skills[$k] }
    # Entries we recognized without a record get recorded as we go.
    foreach ($a in $Plan) {
        if (@('keep') -contains $a.Kind -and -not $skills.ContainsKey($a.Name)) {
            $hash = $null
            if ($Target.Mode -eq 'copy') { $hash = Get-SkillHash -Path $a.Source }
            $skills[$a.Name] = @{ mode = $Target.Mode; source = $a.Source; hash = $hash }
        }
    }
    $backupRoot = Join-Path (Join-Path (Split-Path $Target.Path -Parent) '.killer-skills-backup') (Get-Date -Format 'yyyyMMdd-HHmmss')

    foreach ($kind in $order) {
        foreach ($a in @($Plan | Where-Object { $_.Kind -eq $kind })) {
            switch ($kind) {
                'forget' {
                    $skills.Remove($a.Name)
                }
                'backup-remove' {
                    Move-ToBackup $a.Path $backupRoot $a.Name $RepoRoot | Out-Null
                    $skills.Remove($a.Name)
                }
                'remove' {
                    Remove-OwnedEntry $a.Path
                    $skills.Remove($a.Name)
                }
                'relink' {
                    Remove-SkillLink -Path $a.Path
                    Install-OneSkill $Target $a.Path $a.Source $RepoRoot $skills $a.Name
                }
                'update' {
                    Remove-OwnedEntry $a.Path
                    Install-OneSkill $Target $a.Path $a.Source $RepoRoot $skills $a.Name
                }
                'adopt' {
                    Move-ToBackup $a.Path $backupRoot $a.Name $RepoRoot | Out-Null
                    Install-OneSkill $Target $a.Path $a.Source $RepoRoot $skills $a.Name
                }
                'add' {
                    Install-OneSkill $Target $a.Path $a.Source $RepoRoot $skills $a.Name
                }
            }
            Write-InstallRecord -TargetPath $Target.Path -Repo $RepoRoot -Skills $skills
        }
    }
    Write-InstallRecord -TargetPath $Target.Path -Repo $RepoRoot -Skills $skills
    return $counts
}

# ---------------------------------------------------------------- warnings

function Find-MissingSiblings {
    [CmdletBinding()]
    param(
        [AllowEmptyCollection()][object[]]$Skills = @(),
        [AllowEmptyCollection()][object[]]$AllSkills = @(),
        [Parameter(Mandatory = $true)]$Target
    )
    $installed = @{}
    foreach ($s in $Skills) { if (@($Target.Skip) -notcontains $s.Name) { $installed[$s.Name] = $true } }
    $known = @{}
    foreach ($s in $AllSkills) { $known[$s.Name] = $true }
    $out = @()
    foreach ($s in $Skills) {
        if (-not $installed.ContainsKey($s.Name)) { continue }
        $seen = @{}
        foreach ($f in @(Get-ChildItem -LiteralPath $s.Path -Recurse -File -Filter '*.md' -ErrorAction SilentlyContinue)) {
            $text = [IO.File]::ReadAllText($f.FullName)
            foreach ($m in [regex]::Matches($text, '(?<![\w.])\.\./(?:\.\./)?([a-z0-9]+(?:-[a-z0-9]+)*)/')) {
                $n = $m.Groups[1].Value
                if ($n -eq $s.Name -or $seen.ContainsKey($n)) { continue }
                $seen[$n] = $true
                if ($known.ContainsKey($n) -and -not $installed.ContainsKey($n)) {
                    $out += "$($Target.Name): $($s.Name) references '$n', which is not installed there"
                }
            }
        }
    }
    return $out
}

function Find-PluginOverlap {
    [CmdletBinding()]
    param(
        [AllowEmptyCollection()][object[]]$Skills = @(),
        [string]$PluginsDir
    )
    if (-not $PluginsDir) { $PluginsDir = Join-Path (Get-DefaultHome) '.claude/plugins' }
    if (-not (Test-Path -LiteralPath $PluginsDir -PathType Container)) { return @() }
    $pluginNames = @{}
    foreach ($f in @(Get-ChildItem -LiteralPath $PluginsDir -Recurse -File -Filter 'SKILL.md' -ErrorAction SilentlyContinue)) {
        $n = (Get-SkillFrontmatter -Path $f.FullName).Name
        if ($n) { $pluginNames[$n] = $true }
    }
    $out = @()
    foreach ($s in $Skills) {
        $up = $s.UpstreamName
        if ($up -and $pluginNames.ContainsKey($up)) { $out += "$($s.Name) (plugin skill '$up')" }
        elseif ($pluginNames.ContainsKey($s.Name)) { $out += "$($s.Name) (plugin skill '$($s.Name)')" }
    }
    return $out
}

Export-ModuleMember -Function Get-RepoSkills, Test-RepoSkills, Resolve-Targets, Get-DefaultHome, Get-SkillLinkTarget, New-SkillLink, Remove-SkillLink, Read-InstallRecord, Write-InstallRecord, Get-SkillHash, Get-SyncPlan, Invoke-SyncPlan, Find-MissingSiblings, Find-PluginOverlap
