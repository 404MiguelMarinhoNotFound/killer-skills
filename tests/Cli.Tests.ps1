BeforeAll {
    $script:Install = Join-Path $PSScriptRoot '../install.ps1'
    $script:RealTargets = Join-Path $PSScriptRoot '../targets.json'
    $script:Utf8 = New-Object Text.UTF8Encoding($false)

    function New-TestFile([string]$Path, [string]$Text) {
        $dir = Split-Path -Parent $Path
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        [IO.File]::WriteAllText($Path, $Text, $script:Utf8)
    }
    function New-Skill([string]$Root, [string]$Rel, [string]$Description = 'Does a thing.') {
        $name = Split-Path $Rel -Leaf
        New-TestFile (Join-Path $Root "$Rel/SKILL.md") "---`nname: $name`ndescription: $Description`n---`nBody of $name.`n"
    }
    function Invoke-TestGit([string]$Dir, [string[]]$GitArgs) {
        $out = & git -c user.name=t -c user.email=t@t -c init.defaultBranch=main -C $Dir @GitArgs 2>&1
        if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' '): $out" }
    }
    function Invoke-Install([string[]]$InstallArgs) {
        $out = & pwsh -NoProfile -File $script:Install -HomeDir $script:homeDir -RepoRoot $script:repo @InstallArgs 2>&1
        return [pscustomobject]@{ Code = $LASTEXITCODE; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
    }
}

Describe 'install.ps1' {
    BeforeEach {
        $base = Join-Path $TestDrive ('cli ' + [guid]::NewGuid().ToString('n'))
        $script:repo = Join-Path $base 'repo dir'
        $script:homeDir = Join-Path $base 'home dir'
        New-Item -ItemType Directory -Path $repo, $homeDir -Force | Out-Null
        Copy-Item $RealTargets (Join-Path $repo 'targets.json')
        New-Skill $repo 'fam/x-a'
        New-Skill $repo 'fam/x-b'
        New-Skill $repo 'y-c'
        Invoke-TestGit $repo @('init', '-q')
        Invoke-TestGit $repo @('add', '-A')
        Invoke-TestGit $repo @('commit', '-q', '-m', 'init')
        $script:savedPath = $env:PATH
    }
    AfterEach { $env:PATH = $script:savedPath }

    It '-Check exits 0 on a clean repo' {
        $r = Invoke-Install @('-Check')
        $r.Code | Should -Be 0 -Because $r.Out
        $r.Out | Should -Match 'checked 3 skills: 3 valid, 0 skipped'
    }

    It '-Check exits 1 for a description over 1024' {
        New-Skill $repo 'y-c' ('x' * 1025)
        $r = Invoke-Install @('-Check')
        $r.Code | Should -Be 1
        $r.Out | Should -Match 'over 1024'
    }

    It '-Check ignores listed names' {
        New-Skill $repo 'y-c' ('x' * 1025)
        $cfg = Get-Content -Raw (Join-Path $repo 'targets.json') | ConvertFrom-Json
        $cfg.checkIgnore = @('y-c')
        New-TestFile (Join-Path $repo 'targets.json') ($cfg | ConvertTo-Json -Depth 6)
        $r = Invoke-Install @('-Check')
        $r.Code | Should -Be 0 -Because $r.Out
        $r.Out | Should -Match '\(ignored\)'
    }

    It 'installs into detected targets and reports undetected ones' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        $r = Invoke-Install @()
        $r.Code | Should -Be 0 -Because $r.Out
        $r.Out | Should -Match '(?m)^claude +.*\+3 added'
        $r.Out | Should -Match '(?m)^agents not detected, skipped'
        Test-Path (Join-Path $homeDir '.claude/skills/x-a/SKILL.md') | Should -BeTrue
    }

    It '-WhatIf creates nothing' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        $r = Invoke-Install @('-WhatIf')
        $r.Out | Should -Match '(?m)^would: claude'
        Test-Path (Join-Path $homeDir '.claude/skills') | Should -BeFalse
    }

    It '-Json parses' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        $r = Invoke-Install @('-Json')
        $j = $r.Out | ConvertFrom-Json
        $j.ok | Should -BeTrue
        ($j.targets | Where-Object name -eq 'claude').added | Should -Be 3
        ($j.targets | Where-Object name -eq 'agents').active | Should -BeFalse
    }

    It '-List shows where each skill is installed' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        Invoke-Install @() | Out-Null
        $r = Invoke-Install @('-List')
        $r.Out | Should -Match '(?m)^y-c +local +- +claude\s*$'
    }

    It 'reports skills left in a target that is no longer detected' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        Invoke-Install @() | Out-Null
        New-TestFile (Join-Path $repo 'targets.local.json') '{"targets":{"claude":{"state":"off"}}}'
        $r = Invoke-Install @()
        $r.Out | Should -Match "claude not detected, 3 skills left in .*; run -Uninstall -Target claude to remove them"
    }

    It '-InstallHook writes an executable hook and is idempotent' {
        (Invoke-Install @('-InstallHook')).Code | Should -Be 0
        $hook = Join-Path $repo '.git/hooks/post-merge'
        Get-Content -Raw $hook | Should -Match '# killer-skills'
        Get-Content -Raw $hook | Should -Match '-FromHook'
        if (-not $IsWindows) { (& /usr/bin/stat -c %A $hook) | Should -Match 'x' }
        (Invoke-Install @('-InstallHook')).Code | Should -Be 0
    }

    It '-InstallHook refuses a foreign hook' {
        New-TestFile (Join-Path $repo '.git/hooks/post-merge') "#!/bin/sh`necho mine`n"
        $r = Invoke-Install @('-InstallHook')
        $r.Code | Should -Be 1
        $r.Out | Should -Match 'post-merge hook exists and is not ours'
    }

    It '-FromHook on a feature branch syncs nothing and exits 0' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        Invoke-TestGit $repo @('checkout', '-q', '-b', 'feature')
        $r = Invoke-Install @('-FromHook')
        $r.Code | Should -Be 0
        $r.Out | Should -Match "killer-skills: on 'feature', not 'main'; skills not synced"
        Test-Path (Join-Path $homeDir '.claude/skills') | Should -BeFalse
    }

    It 'warns but installs when run by hand off the default branch' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        Invoke-TestGit $repo @('checkout', '-q', '-b', 'feature')
        $r = Invoke-Install @()
        $r.Out | Should -Match "warning: on 'feature', not 'main'; installing this branch's skills"
        Test-Path (Join-Path $homeDir '.claude/skills/x-a') | Should -BeTrue
    }

    It '-Uninstall -Target claude leaves only foreign folders' {
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude/skills/mine') -Force | Out-Null
        Invoke-Install @() | Out-Null
        $r = Invoke-Install @('-Uninstall', '-Target', 'claude')
        $r.Code | Should -Be 0 -Because $r.Out
        @(Get-ChildItem (Join-Path $homeDir '.claude/skills') -Directory -Force).Name | Should -Be @('mine')
    }

    It 'survives git errors when native errors are terminating (as on Windows PowerShell 5.1)' {
        Remove-Item -LiteralPath (Join-Path $repo '.git') -Recurse -Force
        New-Item -ItemType Directory -Path (Join-Path $homeDir '.claude') | Out-Null
        $cmd = "`$PSNativeCommandUseErrorActionPreference = `$true; & '$Install' -HomeDir '$homeDir' -RepoRoot '$repo'; exit `$LASTEXITCODE"
        $out = & pwsh -NoProfile -Command $cmd 2>&1
        $LASTEXITCODE | Should -Be 0 -Because ($out -join "`n")
        Test-Path (Join-Path $homeDir '.claude/skills/x-a') | Should -BeTrue
    }

    It 'exits 1 on duplicate names' {
        New-Skill $repo 'other/y-c'
        $r = Invoke-Install @()
        $r.Code | Should -Be 1
        $r.Out | Should -Match "duplicate name 'y-c'"
    }
}
