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

Export-ModuleMember -Function Get-RepoSkills, Test-RepoSkills
