# Install every skill in this repo into the agent skills folders, and keep them in sync.
# Runs on Windows PowerShell 5.1 and PowerShell 7+ (Windows, macOS, Linux).
#
#   ./install.ps1                 check the skills, then sync every detected target
#   ./install.ps1 -WhatIf         show what would change, change nothing
#   ./install.ps1 -Target claude  only that target, whether or not it is detected
#   ./install.ps1 -Adopt          take over same-named folders (backed up first)
#   ./install.ps1 -Uninstall      remove everything this script installed, nothing else
#   ./install.ps1 -Check          validate the skills only (CI); exit 1 on a problem
#   ./install.ps1 -List           every skill: name, source, commit, targets installed in
#   ./install.ps1 -Json           print the result as one JSON document
#   ./install.ps1 -InstallHook    sync automatically after every git pull on the default branch
#
# Targets and how they are detected are in targets.json. Per-machine overrides go in
# targets.local.json (git-ignored). Full guide: docs/install.md.

[CmdletBinding()]
param(
    [string]$Target,
    [switch]$WhatIf,
    [switch]$Adopt,
    [switch]$Uninstall,
    [switch]$Check,
    [switch]$List,
    [switch]$Json,
    [switch]$InstallHook,
    [switch]$FromHook,
    [string]$HomeDir,
    [string]$RepoRoot
)

$ErrorActionPreference = 'Stop'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $RepoRoot) { $RepoRoot = $scriptDir }
$RepoRoot = [IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')
Import-Module (Join-Path $scriptDir 'tools/KillerSkills.Install.psm1') -Force
if (-not $HomeDir) { $HomeDir = Get-DefaultHome }

$configPath = Join-Path $RepoRoot 'targets.json'
$localPath = Join-Path $RepoRoot 'targets.local.json'

$lines = New-Object System.Collections.Generic.List[string]
function Say([string]$Text) {
    if ($Json) { $lines.Add($Text) } else { Write-Output $Text }
}

function Get-GitValue([string[]]$GitArgs) {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { return $null }
    # git writes to stderr when it has no answer (not a repo, no origin/HEAD). On Windows
    # PowerShell 5.1 that stderr becomes an error record, which 'Stop' would make fatal.
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    $out = & git -C $RepoRoot @GitArgs 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $out) { return $null }
    return ([string]@($out)[0]).Trim()
}

function Get-DefaultBranch {
    $ref = Get-GitValue @('symbolic-ref', '--short', 'refs/remotes/origin/HEAD')
    if ($ref) { return ($ref -replace '^origin/', '') }
    return 'main'
}

function Install-Hook {
    $gitDir = Get-GitValue @('rev-parse', '--absolute-git-dir')
    if (-not $gitDir) { throw "not a git repository: $RepoRoot" }
    $hooks = Join-Path $gitDir 'hooks'
    if (-not (Test-Path -LiteralPath $hooks)) { New-Item -ItemType Directory -Path $hooks -Force | Out-Null }
    $hook = Join-Path $hooks 'post-merge'
    if ((Test-Path -LiteralPath $hook) -and -not ((Get-Content -Raw -LiteralPath $hook) -match '# killer-skills')) {
        Write-Output "post-merge hook exists and is not ours: $hook"
        exit 1
    }
    $body = @(
        '#!/bin/sh'
        '# killer-skills: sync agent skills after a pull'
        'if command -v pwsh >/dev/null 2>&1; then PS=pwsh; else PS=powershell; fi'
        '"$PS" -NoProfile -ExecutionPolicy Bypass -File "$(git rev-parse --show-toplevel)/install.ps1" -FromHook'
        'exit 0'
    ) -join "`n"
    [IO.File]::WriteAllText($hook, $body + "`n", (New-Object Text.UTF8Encoding($false)))
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { & chmod +x $hook }
    Write-Output "installed $hook"
}

if ($InstallHook) {
    Install-Hook
    exit 0
}

# Hook runs only sync the default branch, and never fail the git operation.
$branch = Get-GitValue @('rev-parse', '--abbrev-ref', 'HEAD')
$default = Get-DefaultBranch
if ($FromHook -and $branch -and $branch -ne $default) {
    Write-Output "killer-skills: on '$branch', not '$default'; skills not synced"
    exit 0
}

try {
    $config = Get-Content -Raw -Encoding UTF8 -LiteralPath $configPath | ConvertFrom-Json
    $ignore = @()
    if ($config.PSObject.Properties['checkIgnore']) { $ignore = @($config.checkIgnore) }

    $all = Get-RepoSkills -Root $RepoRoot
    $checked = Test-RepoSkills -Skills $all
    $result = [ordered]@{ ok = $true; skipped = @(); targets = @(); notes = @() }

    foreach ($f in $checked.Fatal) { Say "error: $f" }
    foreach ($s in $checked.Skipped) {
        $suffix = ''
        if ($ignore -contains $s.Name) { $suffix = ' (ignored)' }
        Say "skipped $($s.Name): $($s.Problems -join '; ')$suffix"
        $result.skipped += [ordered]@{ name = $s.Name; problems = @($s.Problems); ignored = ($ignore -contains $s.Name) }
    }

    $targets = Resolve-Targets -ConfigPath $configPath -LocalPath $localPath -HomeDir $HomeDir -Only $Target

    if ($Check) {
        $counted = @($checked.Skipped | Where-Object { $ignore -notcontains $_.Name })
        foreach ($t in $targets) {
            foreach ($w in @(Find-MissingSiblings -Skills $checked.Valid -AllSkills $all -Target $t)) { Say "warning: $w" }
        }
        Say "checked $(@($all).Count) skills: $(@($checked.Valid).Count) valid, $(@($checked.Skipped).Count) skipped"
        $result.ok = ($checked.Fatal.Count -eq 0 -and $counted.Count -eq 0)
        if ($Json) { $result | ConvertTo-Json -Depth 8 }
        if ($result.ok) { exit 0 } else { exit 1 }
    }

    if ($checked.Fatal.Count -gt 0) {
        $result.ok = $false
        if ($Json) { $result | ConvertTo-Json -Depth 8 }
        exit 1
    }

    if ($List) {
        $records = @{}
        foreach ($t in $targets) { $records[$t.Name] = Read-InstallRecord -TargetPath $t.Path }
        $rows = foreach ($s in $all) {
            $src = 'local'
            if ($s.Metadata.ContainsKey('ks-source')) { $src = $s.Metadata['ks-source'] }
            $commit = '-'
            if ($s.Metadata.ContainsKey('ks-commit')) { $commit = ([string]$s.Metadata['ks-commit']).Substring(0, [Math]::Min(7, ([string]$s.Metadata['ks-commit']).Length)) }
            $in = @($targets | Where-Object { $records[$_.Name].Skills.ContainsKey($s.Name) } | ForEach-Object { $_.Name }) -join ', '
            [pscustomobject]@{ Name = $s.Name; Source = $src; Commit = $commit; Installed = $in }
        }
        if ($Json) { @($rows) | ConvertTo-Json -Depth 4; exit 0 }
        $w1 = [Math]::Max(4, (@($rows | ForEach-Object { $_.Name.Length }) | Measure-Object -Maximum).Maximum)
        $w2 = [Math]::Max(6, (@($rows | ForEach-Object { $_.Source.Length }) | Measure-Object -Maximum).Maximum)
        Write-Output ('{0}  {1}  {2}  {3}' -f 'Name'.PadRight($w1), 'Source'.PadRight($w2), 'Commit '.PadRight(7), 'Installed in')
        foreach ($r in $rows) {
            Write-Output (('{0}  {1}  {2}  {3}' -f $r.Name.PadRight($w1), $r.Source.PadRight($w2), $r.Commit.PadRight(7), $r.Installed).TrimEnd())
        }
        exit 0
    }

    if (-not $FromHook -and $branch -and $branch -ne 'HEAD' -and $branch -ne $default) {
        Say "warning: on '$branch', not '$default'; installing this branch's skills"
    }

    $prefix = ''
    if ($WhatIf) { $prefix = 'would: ' }

    foreach ($t in $targets) {
        $record = Read-InstallRecord -TargetPath $t.Path
        $run = $t.Active
        if ($Uninstall -and -not $Target) { $run = $record.Exists -or $t.Active }
        $entry = [ordered]@{ name = $t.Name; path = $t.Path; active = [bool]$run; detectedBy = $t.DetectedBy; added = 0; updated = 0; removed = 0; conflicts = 0; actions = @() }

        if (-not $run) {
            $left = $record.Skills.Count
            if ($left -gt 0) { Say "$($t.Name) not detected, $left skills left in $($t.Path); run -Uninstall -Target $($t.Name) to remove them" }
            else { Say "$($t.Name) not detected, skipped" }
            $result.targets += $entry
            continue
        }

        $plan = @(Get-SyncPlan -Target $t -Skills $checked.Valid -RepoRoot $RepoRoot -Adopt:$Adopt -Uninstall:$Uninstall)
        $counts = Invoke-SyncPlan -Plan $plan -Target $t -RepoRoot $RepoRoot -WhatIf:$WhatIf
        $entry.added = $counts.Added; $entry.updated = $counts.Updated; $entry.removed = $counts.Removed; $entry.conflicts = $counts.Conflicts

        Say ('{0}{1} {2}  +{3} added  ~{4} updated  -{5} removed  !{6} conflicts' -f $prefix, $t.Name.PadRight(8), $t.Path, $counts.Added, $counts.Updated, $counts.Removed, $counts.Conflicts)
        foreach ($a in $plan) {
            if ($a.Kind -eq 'keep') { continue }
            $entry.actions += [ordered]@{ kind = $a.Kind; name = $a.Name; reason = $a.Reason }
            switch ($a.Kind) {
                'add' { Say "  + $($a.Name)" }
                'adopt' { Say "  + $($a.Name) (adopted, old folder backed up)" }
                'remove' { Say "  - $($a.Name)" }
                'backup-remove' { Say "  - $($a.Name) (backed up: $($a.Reason))" }
                'update' { Say "  ~ $($a.Name)" }
                'relink' { Say "  ~ $($a.Name) (relinked)" }
                'conflict' { Say "  ! $($a.Name): $($a.Reason)" }
                'forget' { Say "  ? $($a.Name): $($a.Reason)" }
                'note' { Say "  note: $($a.Reason)" }
            }
        }
        if (-not $Uninstall) {
            foreach ($w in @(Find-MissingSiblings -Skills $checked.Valid -AllSkills $all -Target $t)) { Say "  warning: $w" }
        }
        $result.targets += $entry
    }

    if (-not $Uninstall) {
        foreach ($o in @(Find-PluginOverlap -Skills $checked.Valid -PluginsDir (Join-Path $HomeDir '.claude/plugins'))) {
            $note = "note: $o also comes from a Claude Code plugin; add it to skip.claude to avoid loading it twice"
            Say $note
            $result.notes += $note
        }
    }

    if ($Json) { $result | ConvertTo-Json -Depth 8 }
    exit 0
}
catch {
    if ($FromHook) {
        Write-Output "killer-skills: sync failed: $($_.Exception.Message)"
        exit 0
    }
    throw
}
