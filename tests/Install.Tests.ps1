BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../tools/KillerSkills.Install.psm1') -Force
    $script:Utf8 = New-Object Text.UTF8Encoding($false)

    function New-TestFile([string]$Path, [string]$Text) {
        $dir = Split-Path -Parent $Path
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        [IO.File]::WriteAllText($Path, $Text, $script:Utf8)
    }

    function New-Skill([string]$Root, [string]$Rel, [string]$Name, [string]$Description = 'Does a thing.') {
        if (-not $Name) { $Name = Split-Path $Rel -Leaf }
        New-TestFile (Join-Path $Root "$Rel/SKILL.md") "---`nname: $Name`ndescription: $Description`n---`nBody of $Name.`n"
    }

    function New-TestRoot([string]$Label) {
        $p = Join-Path $TestDrive ("$Label " + [guid]::NewGuid().ToString('n'))
        New-Item -ItemType Directory -Path $p -Force | Out-Null
        return $p
    }
}

Describe 'Discovery' {
    BeforeEach {
        $script:root = New-TestRoot 'repo root'
        New-Skill $root 'fam/a-one'
        New-Skill $root 'fam/a-one/sub' 'sub'
        New-Skill $root 'b-two'
        New-Skill $root '.hidden/c'
        New-TestFile (Join-Path $root 'docs/readme.md') 'docs'
    }

    It 'finds top-most skills only' {
        (Get-RepoSkills -Root $root).Name | Should -Be @('a-one', 'b-two')
    }

    It 'uses forward slashes in RelPath' {
        (Get-RepoSkills -Root $root | Where-Object Name -eq 'a-one').RelPath | Should -Be 'fam/a-one'
    }

    It 'reads UpstreamName from provenance metadata' {
        New-TestFile (Join-Path $root 'b-two/SKILL.md') "---`nname: b-two`ndescription: d`nmetadata:`n  ks-upstream-name: two`n---`n"
        (Get-RepoSkills -Root $root | Where-Object Name -eq 'b-two').UpstreamName | Should -Be 'two'
        (Get-RepoSkills -Root $root | Where-Object Name -eq 'a-one').UpstreamName | Should -BeNullOrEmpty
    }

    It 'treats duplicate names as fatal' {
        New-Skill $root 'other/a-one'
        $r = Test-RepoSkills -Skills (Get-RepoSkills -Root $root)
        $r.Fatal.Count | Should -Be 1
        $r.Fatal[0] | Should -Match "duplicate name 'a-one'"
    }

    It 'skips one skill with a description over 1024 and keeps the rest' {
        New-Skill $root 'b-two' -Description ('x' * 1025)
        $r = Test-RepoSkills -Skills (Get-RepoSkills -Root $root)
        $r.Skipped.Name | Should -Be @('b-two')
        $r.Skipped[0].Problems | Should -Match 'description is 1025 characters, over 1024'
        $r.Valid.Name | Should -Be @('a-one')
        $r.Fatal.Count | Should -Be 0
    }

    It 'skips a missing description' {
        New-TestFile (Join-Path $root 'b-two/SKILL.md') "---`nname: b-two`n---`n"
        (Test-RepoSkills -Skills (Get-RepoSkills -Root $root)).Skipped[0].Problems | Should -Contain 'missing description'
    }

    It 'skips a name that does not match its folder' {
        New-Skill $root 'b-two' -Name 'bee-two'
        (Test-RepoSkills -Skills (Get-RepoSkills -Root $root)).Skipped[0].Problems | Should -Contain "name 'bee-two' does not match folder 'b-two'"
    }

    It 'skips an uppercase name' {
        New-Skill $root 'B-Two' -Name 'B-Two'
        $r = Test-RepoSkills -Skills (Get-RepoSkills -Root $root)
        ($r.Skipped | Where-Object Name -eq 'B-Two').Problems | Should -Contain "name 'B-Two' must be lowercase letters, digits and single hyphens"
    }

    It 'skips a name longer than 64' {
        $long = 'a' * 65
        New-Skill $root $long
        ((Test-RepoSkills -Skills (Get-RepoSkills -Root $root)).Skipped | Where-Object Name -eq $long).Problems | Should -Contain 'name longer than 64'
    }
}

Describe 'Targets' {
    BeforeEach {
        $script:home_ = New-TestRoot 'home dir'
        $script:config = Join-Path $PSScriptRoot '../targets.json'
        $script:local = Join-Path (New-TestRoot 'cfg') 'targets.local.json'
        # Commands named claude/codex must not leak in from the machine running the tests.
        $script:savedPath = $env:PATH
        $env:PATH = ''
    }
    AfterEach { $env:PATH = $script:savedPath }

    It 'activates nothing when nothing is detected' {
        $t = Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_
        $t.Name | Should -Be @('claude', 'agents')
        @($t | Where-Object Active).Count | Should -Be 0
    }

    It 'detects a folder sign' {
        New-Item -ItemType Directory -Path (Join-Path $home_ '.claude') | Out-Null
        $c = Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ | Where-Object Name -eq 'claude'
        $c.Active | Should -BeTrue
        $c.DetectedBy | Should -Be 'dir ~/.claude'
    }

    It 'detects a glob sign' {
        New-Item -ItemType Directory -Path (Join-Path $home_ '.vscode/extensions/github.copilot-chat-0.30.0') -Force | Out-Null
        $a = Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ | Where-Object Name -eq 'agents'
        $a.Active | Should -BeTrue
        $a.DetectedBy | Should -Be 'glob ~/.vscode/extensions/github.copilot-chat-*'
    }

    It 'detects a command sign' {
        $bin = New-TestRoot 'bin dir'
        $exe = Join-Path $bin 'codex'
        New-TestFile $exe "#!/bin/sh`n"
        if (-not (Test-Path variable:IsWindows) -or -not $IsWindows) { & /bin/chmod +x $exe }
        else { Rename-Item $exe 'codex.cmd' }
        $env:PATH = $bin
        $a = Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ | Where-Object Name -eq 'agents'
        $a.Active | Should -BeTrue
        $a.DetectedBy | Should -Be 'command codex'
    }

    It 'lets a local off win over detection' {
        New-Item -ItemType Directory -Path (Join-Path $home_ '.claude') | Out-Null
        New-TestFile $local '{"targets":{"claude":{"state":"off"}}}'
        (Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ | Where-Object Name -eq 'claude').Active | Should -BeFalse
    }

    It 'lets a local on win without detection' {
        New-TestFile $local '{"targets":{"agents":{"state":"on"}}}'
        (Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ | Where-Object Name -eq 'agents').Active | Should -BeTrue
    }

    It 'activates only the -Only target' {
        New-Item -ItemType Directory -Path (Join-Path $home_ '.claude') | Out-Null
        $t = Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ -Only 'agents'
        @($t | Where-Object Active).Name | Should -Be @('agents')
    }

    It 'throws for an unknown -Only' {
        { Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ -Only 'nope' } | Should -Throw "unknown target 'nope'. Known: claude, agents"
    }

    It 'merges skip lists' {
        $cfg2 = Join-Path (New-TestRoot 'cfg2') 'targets.json'
        New-TestFile $cfg2 '{"targets":{"claude":{"path":"~/.claude/skills","detect":[]}},"skip":{"claude":["a"]}}'
        New-TestFile $local '{"skip":{"claude":["b"]}}'
        (Resolve-Targets -ConfigPath $cfg2 -LocalPath $local -HomeDir $home_).Skip | Should -Be @('a', 'b')
    }

    It 'expands ~ into a home with a space and defaults mode to link' {
        $c = Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ | Where-Object Name -eq 'claude'
        $c.Path | Should -Be ([IO.Path]::GetFullPath((Join-Path $home_ '.claude/skills')))
        $c.Mode | Should -Be 'link'
    }

    It 'lets a local file change path and mode' {
        New-TestFile $local '{"targets":{"agents":{"mode":"copy","path":"~/x/skills"}}}'
        $a = Resolve-Targets -ConfigPath $config -LocalPath $local -HomeDir $home_ | Where-Object Name -eq 'agents'
        $a.Mode | Should -Be 'copy'
        $a.Path | Should -Be ([IO.Path]::GetFullPath((Join-Path $home_ 'x/skills')))
    }
}

Describe 'Links' {
    BeforeEach {
        $script:repo = New-TestRoot 'repo dir'
        $script:agent = New-TestRoot 'agent dir'
        New-Skill $repo 's'
    }

    It 'creates a link that resolves to the source' {
        New-SkillLink -Path (Join-Path $agent 's') -Target (Join-Path $repo 's')
        Get-Content -Raw (Join-Path $agent 's/SKILL.md') | Should -Match 'Body of s'
        Get-SkillLinkTarget -Path (Join-Path $agent 's') | Should -Be (Join-Path $repo 's')
    }

    It 'refuses to create a link over an existing path' {
        New-Item -ItemType Directory -Path (Join-Path $agent 's') | Out-Null
        { New-SkillLink -Path (Join-Path $agent 's') -Target (Join-Path $repo 's') } | Should -Throw
    }

    It 'removes the link and keeps the source' {
        $link = Join-Path $agent 's'
        New-SkillLink -Path $link -Target (Join-Path $repo 's')
        Remove-SkillLink -Path $link
        Test-Path -LiteralPath $link | Should -BeFalse
        Test-Path -LiteralPath (Join-Path $repo 's/SKILL.md') | Should -BeTrue
    }

    It 'refuses to remove a real folder' {
        $real = Join-Path $agent 'real'
        New-Skill $agent 'real'
        { Remove-SkillLink -Path $real } | Should -Throw "not a link: $real"
        Test-Path -LiteralPath (Join-Path $real 'SKILL.md') | Should -BeTrue
    }

    It 'returns null for a real folder, a file and a missing path' {
        New-Skill $agent 'real'
        New-TestFile (Join-Path $agent 'file') 'x'
        Get-SkillLinkTarget -Path (Join-Path $agent 'real') | Should -BeNullOrEmpty
        Get-SkillLinkTarget -Path (Join-Path $agent 'file') | Should -BeNullOrEmpty
        Get-SkillLinkTarget -Path (Join-Path $agent 'missing') | Should -BeNullOrEmpty
    }

    It 'handles a dangling link' {
        $link = Join-Path $agent 's'
        New-SkillLink -Path $link -Target (Join-Path $repo 's')
        Remove-Item -LiteralPath (Join-Path $repo 's') -Recurse -Force
        Get-SkillLinkTarget -Path $link | Should -Be (Join-Path $repo 's')
        Remove-SkillLink -Path $link
        @(Get-ChildItem -LiteralPath $agent -Force).Count | Should -Be 0
    }

    It 'resolves a relative sibling path through links' {
        New-Skill $repo 'fam/a'
        New-Skill $repo 'fam/b'
        New-TestFile (Join-Path $repo 'fam/b/x.md') 'sibling file'
        New-SkillLink -Path (Join-Path $agent 'a') -Target (Join-Path $repo 'fam/a')
        New-SkillLink -Path (Join-Path $agent 'b') -Target (Join-Path $repo 'fam/b')
        Get-Content -Raw (Join-Path (Join-Path $agent 'a') '../b/x.md') | Should -Be 'sibling file'
    }
}
