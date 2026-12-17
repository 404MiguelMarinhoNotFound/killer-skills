BeforeAll {
    $script:PullScript = Join-Path $PSScriptRoot '../pull.ps1'
    $script:Utf8 = New-Object Text.UTF8Encoding($false)

    function New-TestFile([string]$Path, [string]$Text) {
        $dir = Split-Path -Parent $Path
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        [IO.File]::WriteAllText($Path, $Text, $script:Utf8)
    }

    function Invoke-TestGit {
        param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
        $out = & git -c user.name=t -c user.email=t@t -c init.defaultBranch=main @GitArgs 2>&1
        if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' '): $out" }
        return $out
    }

    # An upstream repo with skills/retro and skills/ea (ea points at ../retro/).
    function New-Upstream([string]$Dir, [hashtable]$Files) {
        New-Item -ItemType Directory -Path $Dir -Force | Out-Null
        Invoke-TestGit init -q $Dir | Out-Null
        foreach ($k in $Files.Keys) { New-TestFile (Join-Path $Dir $k) $Files[$k] }
        Invoke-TestGit -C $Dir add -A | Out-Null
        Invoke-TestGit -C $Dir commit -q -m init | Out-Null
        return ((Invoke-TestGit -C $Dir rev-parse HEAD) | Select-Object -First 1).Trim()
    }

    function Invoke-Pull([string]$Root, [string[]]$PullArgs) {
        $env:KILLER_SKILLS_PULL_REPO_ROOT = $Root
        try {
            $out = & pwsh -NoProfile -File $script:PullScript -NoInstall @PullArgs 2>&1
            return @{ Code = $LASTEXITCODE; Out = ($out | Out-String) }
        }
        finally { Remove-Item Env:KILLER_SKILLS_PULL_REPO_ROOT -ErrorAction SilentlyContinue }
    }

    function Set-Sources([string]$Root, [hashtable]$Skills) {
        $json = @{ skills = $Skills; local = @() } | ConvertTo-Json -Depth 6
        New-TestFile (Join-Path $Root 'sources.json') $json
    }

    $script:BaseFiles = @{
        'skills/retro/SKILL.md' = "---`nname: retro`ndescription: Run a retro.`n---`nRetro body.`n"
        'skills/ea/SKILL.md'    = "---`nname: ea`ndescription: Exec assistant.`n---`nSee ``../retro/SKILL.md`` and run /retro.`n"
    }
}

Describe 'pull.ps1 labels' {
    BeforeEach {
        $script:base = Join-Path $TestDrive ("pull run " + [guid]::NewGuid().ToString('n'))
        $script:up = Join-Path $base 'up stream'
        $script:root = Join-Path $base 'killer skills'
        New-Item -ItemType Directory -Path $root -Force | Out-Null
        $script:commit = New-Upstream $up $BaseFiles
        $script:url = (New-Object Uri ((Resolve-Path $up).Path)).AbsoluteUri
    }

    It 'labels folders and names' {
        Set-Sources $root @{ fam = @{ repo = $url; subdir = 'skills'; label = 'mattpocock' } }
        $r = Invoke-Pull $root @()
        $r.Code | Should -Be 0 -Because $r.Out
        Test-Path (Join-Path $root 'fam/mattpocock-retro/SKILL.md') | Should -BeTrue
        [IO.File]::ReadAllText((Join-Path $root 'fam/mattpocock-retro/SKILL.md')) | Should -Match '(?m)^name: mattpocock-retro$'
    }

    It 'rewrites sibling paths and invocations' {
        Set-Sources $root @{ fam = @{ repo = $url; subdir = 'skills'; label = 'mattpocock' } }
        (Invoke-Pull $root @()).Code | Should -Be 0
        $ea = [IO.File]::ReadAllText((Join-Path $root 'fam/mattpocock-ea/SKILL.md'))
        $ea | Should -Match ([regex]::Escape('../mattpocock-retro/SKILL.md'))
        $ea | Should -Match ([regex]::Escape('/mattpocock-retro.'))
    }

    It 'stamps provenance' {
        Set-Sources $root @{ fam = @{ repo = $url; subdir = 'skills'; label = 'mattpocock' } }
        (Invoke-Pull $root @()).Code | Should -Be 0
        $text = [IO.File]::ReadAllText((Join-Path $root 'fam/mattpocock-retro/SKILL.md'))
        $text | Should -Match '(?m)^  ks-upstream-name: retro$'
        $text | Should -Match ("(?m)^  ks-commit: $commit$")
        $text | Should -Match '(?m)^  ks-via: killer-skills$'
        $text | Should -Match ('(?m)^  ks-source: "?' + [regex]::Escape($url) + '#skills"?$')
    }

    It 'records names in the lock' {
        Set-Sources $root @{ fam = @{ repo = $url; subdir = 'skills'; label = 'mattpocock' } }
        (Invoke-Pull $root @()).Code | Should -Be 0
        $lock = Get-Content -Raw (Join-Path $root 'sources.lock.json') | ConvertFrom-Json
        $lock.fam.names.retro | Should -Be 'mattpocock-retro'
        $lock.fam.names.ea | Should -Be 'mattpocock-ea'
    }

    It 'does not repeat a label already in the name' {
        Set-Sources $root @{ fam = @{ repo = $url; subdir = 'skills'; label = 'retro' } }
        (Invoke-Pull $root @()).Code | Should -Be 0
        Test-Path (Join-Path $root 'fam/retro/SKILL.md') | Should -BeTrue
        Test-Path (Join-Path $root 'fam/retro-ea/SKILL.md') | Should -BeTrue
    }

    It 'requires a single-skill key to match the final name' {
        Set-Sources $root @{ 'ui/ui-x' = @{ repo = $url; subdir = 'skills/retro'; label = 'mattpocock' } }
        $r = Invoke-Pull $root @()
        $r.Code | Should -Not -Be 0
        $r.Out | Should -Match ([regex]::Escape("rename the key to 'ui/mattpocock-retro'"))
    }

    It 'accepts a single-skill key that matches' {
        Set-Sources $root @{ 'ui/mattpocock-retro' = @{ repo = $url; subdir = 'skills/retro'; label = 'mattpocock' } }
        $r = Invoke-Pull $root @()
        $r.Code | Should -Be 0 -Because $r.Out
        [IO.File]::ReadAllText((Join-Path $root 'ui/mattpocock-retro/SKILL.md')) | Should -Match '(?m)^name: mattpocock-retro$'
    }

    It 'refuses prefix' {
        Set-Sources $root @{ fam = @{ repo = $url; subdir = 'skills'; prefix = 'm-' } }
        $r = Invoke-Pull $root @()
        $r.Code | Should -Not -Be 0
        $r.Out | Should -Match ([regex]::Escape('replaced by "label"'))
    }

    It 'flattens grouped skills' {
        $up2 = Join-Path $base 'grouped'
        New-Upstream $up2 @{ 'skills/group/retro/SKILL.md' = "---`nname: retro`ndescription: d`n---`n" } | Out-Null
        $url2 = (New-Object Uri ((Resolve-Path $up2).Path)).AbsoluteUri
        Set-Sources $root @{ fam = @{ repo = $url2; subdir = 'skills'; label = 'm'; flatten = $true } }
        $r = Invoke-Pull $root @()
        $r.Code | Should -Be 0 -Because $r.Out
        Test-Path (Join-Path $root 'fam/m-retro/SKILL.md') | Should -BeTrue
    }

    It 'is idempotent' {
        Set-Sources $root @{ fam = @{ repo = $url; subdir = 'skills'; label = 'mattpocock' } }
        (Invoke-Pull $root @()).Code | Should -Be 0
        $first = [IO.File]::ReadAllText((Join-Path $root 'fam/mattpocock-ea/SKILL.md'))
        (Invoke-Pull $root @()).Code | Should -Be 0
        $second = [IO.File]::ReadAllText((Join-Path $root 'fam/mattpocock-ea/SKILL.md'))
        $second | Should -Be $first
        ([regex]::Matches($second, 'ks-commit:')).Count | Should -Be 1
        @(Get-ChildItem (Join-Path $root 'fam') -Directory).Name | Should -Be @('mattpocock-ea', 'mattpocock-retro')
    }
}
