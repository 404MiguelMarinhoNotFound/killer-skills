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

Describe 'Sync' {
    BeforeAll {
        function New-Target([string]$Path, [string]$Mode = 'link', [string[]]$Skip = @()) {
            return [pscustomobject]@{ Name = 'claude'; Path = $Path; Mode = $Mode; State = 'auto'; Detected = $true; DetectedBy = 'dir ~/.claude'; Active = $true; Skip = $Skip }
        }
        function Get-Valid([string]$Repo) { return (Test-RepoSkills -Skills (Get-RepoSkills -Root $Repo)).Valid }
        function Invoke-Sync($Target, [string]$Repo, [switch]$Adopt, [switch]$Uninstall, [switch]$WhatIf) {
            $plan = Get-SyncPlan -Target $Target -Skills (Get-Valid $Repo) -RepoRoot $Repo -Adopt:$Adopt -Uninstall:$Uninstall
            $counts = Invoke-SyncPlan -Plan $plan -Target $Target -RepoRoot $Repo -WhatIf:$WhatIf
            return [pscustomobject]@{ Plan = $plan; Counts = $counts }
        }
        function Get-Kinds($Plan) { return @($Plan | Where-Object { $_.Kind -ne 'keep' } | ForEach-Object { "$($_.Kind) $($_.Name)" }) }
        function Get-Listing([string]$Dir) {
            if (-not (Test-Path -LiteralPath $Dir)) { return '' }
            return ((Get-ChildItem -LiteralPath $Dir -Force -Recurse | ForEach-Object { $_.FullName.Substring($Dir.Length) } | Sort-Object) -join "`n")
        }
    }

    BeforeEach {
        $script:repo = New-TestRoot 'repo A'
        New-Skill $repo 'fam/x-a'
        New-Skill $repo 'fam/x-b'
        New-Skill $repo 'y-c'
        $script:tdir = Join-Path (New-TestRoot 'home dir') '.claude/skills'
        New-Item -ItemType Directory -Path $tdir -Force | Out-Null
        $script:target = New-Target $tdir
    }

    It 'adds every skill on the first install' {
        $r = Invoke-Sync $target $repo
        $r.Counts.Added | Should -Be 3
        foreach ($n in 'x-a', 'x-b', 'y-c') { Get-SkillLinkTarget -Path (Join-Path $tdir $n) | Should -Not -BeNullOrEmpty }
        $rec = Get-Content -Raw (Join-Path $tdir '.killer-skills.json') | ConvertFrom-Json
        @($rec.skills.PSObject.Properties).Count | Should -Be 3
        $rec.repo | Should -Be ([IO.Path]::GetFullPath($repo))
    }

    It 'keeps everything on a second run' {
        Invoke-Sync $target $repo | Out-Null
        $r = Invoke-Sync $target $repo
        Get-Kinds $r.Plan | Should -BeNullOrEmpty
        $r.Counts.Added + $r.Counts.Removed + $r.Counts.Updated + $r.Counts.Conflicts | Should -Be 0
    }

    It 'removes exactly the skills removed upstream' {
        Invoke-Sync $target $repo | Out-Null
        Remove-Item -LiteralPath (Join-Path $repo 'fam/x-b') -Recurse -Force
        $r = Invoke-Sync $target $repo
        Get-Kinds $r.Plan | Should -Be @('remove x-b')
        Test-Path -LiteralPath (Join-Path $tdir 'x-b') | Should -BeFalse
        $null -eq (Get-Item -LiteralPath (Join-Path $tdir 'x-b') -Force -ErrorAction SilentlyContinue) | Should -BeTrue
        Get-SkillLinkTarget -Path (Join-Path $tdir 'x-a') | Should -Not -BeNullOrEmpty
        Get-SkillLinkTarget -Path (Join-Path $tdir 'y-c') | Should -Not -BeNullOrEmpty
    }

    It 'handles a rename upstream as remove plus add' {
        Invoke-Sync $target $repo | Out-Null
        Remove-Item -LiteralPath (Join-Path $repo 'y-c') -Recurse -Force
        New-Skill $repo 'y-d'
        (Get-Kinds (Invoke-Sync $target $repo).Plan | Sort-Object) | Should -Be @('add y-d', 'remove y-c')
    }

    It 'reports a foreign same-name folder as a conflict and leaves it' {
        New-Skill $tdir 'x-a' -Description 'mine'
        $r = Invoke-Sync $target $repo
        $c = $r.Plan | Where-Object Name -eq 'x-a'
        $c.Kind | Should -Be 'conflict'
        $c.Reason | Should -Be 'exists, not installed by killer-skills'
        Get-Content -Raw (Join-Path $tdir 'x-a/SKILL.md') | Should -Match 'description: mine'
        $r.Counts.Conflicts | Should -Be 1
    }

    It 'backs up then links with -Adopt' {
        New-Skill $tdir 'x-a' -Description 'mine'
        $r = Invoke-Sync $target $repo -Adopt
        ($r.Plan | Where-Object Name -eq 'x-a').Kind | Should -Be 'adopt'
        Get-SkillLinkTarget -Path (Join-Path $tdir 'x-a') | Should -Not -BeNullOrEmpty
        $backup = @(Get-ChildItem -LiteralPath (Join-Path (Split-Path $tdir -Parent) '.killer-skills-backup') -Recurse -Filter SKILL.md)
        $backup.Count | Should -Be 1
        Get-Content -Raw $backup[0].FullName | Should -Match 'description: mine'
    }

    It 'never touches foreign folders' {
        New-Skill $tdir 'mine'
        Invoke-Sync $target $repo | Out-Null
        Remove-Item -LiteralPath (Join-Path $repo 'y-c') -Recurse -Force
        Invoke-Sync $target $repo | Out-Null
        Get-Content -Raw (Join-Path $tdir 'mine/SKILL.md') | Should -Match 'Body of mine'
        (Get-Content -Raw (Join-Path $tdir '.killer-skills.json') | ConvertFrom-Json).skills.PSObject.Properties.Name | Should -Not -Contain 'mine'
    }

    It 'backs up a hand-edited copy instead of deleting it' {
        $t = New-Target $tdir 'copy'
        Invoke-Sync $t $repo | Out-Null
        Test-Path -LiteralPath (Join-Path $tdir 'x-a/.killer-skills') | Should -BeTrue
        Add-Content -LiteralPath (Join-Path $tdir 'x-a/SKILL.md') -Value 'my edit'
        Remove-Item -LiteralPath (Join-Path $repo 'fam/x-a') -Recurse -Force
        $r = Invoke-Sync $t $repo
        Get-Kinds $r.Plan | Should -Be @('backup-remove x-a')
        Test-Path -LiteralPath (Join-Path $tdir 'x-a') | Should -BeFalse
        $backup = @(Get-ChildItem -LiteralPath (Join-Path (Split-Path $tdir -Parent) '.killer-skills-backup') -Recurse -Filter SKILL.md)
        Get-Content -Raw $backup[0].FullName | Should -Match 'my edit'
    }

    It 'refreshes a copy when the repo changes' {
        $t = New-Target $tdir 'copy'
        Invoke-Sync $t $repo | Out-Null
        Add-Content -LiteralPath (Join-Path $repo 'fam/x-a/SKILL.md') -Value 'upstream change'
        $r = Invoke-Sync $t $repo
        Get-Kinds $r.Plan | Should -Be @('update x-a')
        Get-Content -Raw (Join-Path $tdir 'x-a/SKILL.md') | Should -Match 'upstream change'
        (Get-Kinds (Invoke-Sync $t $repo).Plan) | Should -BeNullOrEmpty
    }

    It 'removes a skipped skill from the target' {
        Invoke-Sync $target $repo | Out-Null
        $r = Invoke-Sync (New-Target $tdir 'link' @('y-c')) $repo
        Get-Kinds $r.Plan | Should -Be @('remove y-c')
    }

    It 'removes only its own skills with -Uninstall' {
        New-Skill $tdir 'mine'
        Invoke-Sync $target $repo | Out-Null
        $r = Invoke-Sync $target $repo -Uninstall
        $r.Counts.Removed | Should -Be 3
        @(Get-ChildItem -LiteralPath $tdir -Directory -Force).Name | Should -Be @('mine')
    }

    It 'changes nothing with -WhatIf' {
        $before = Get-Listing $tdir
        $r = Invoke-Sync $target $repo -WhatIf
        $r.Counts.Added | Should -Be 3
        Get-Listing $tdir | Should -Be $before
    }

    It 'creates a missing target folder' {
        $t = New-Target (Join-Path $tdir 'deeper/skills')
        (Invoke-Sync $t $repo).Counts.Added | Should -Be 3
        Test-Path -LiteralPath (Join-Path $tdir 'deeper/skills/x-a/SKILL.md') | Should -BeTrue
    }

    It 'treats a file and a dangling foreign link with our name as conflicts' {
        New-TestFile (Join-Path $tdir 'x-a') 'a file'
        $elsewhere = New-TestRoot 'elsewhere'
        New-SkillLink -Path (Join-Path $tdir 'x-b') -Target (Join-Path $elsewhere 'gone')
        $r = Invoke-Sync $target $repo
        ($r.Plan | Where-Object { $_.Kind -eq 'conflict' }).Name | Sort-Object | Should -Be @('x-a', 'x-b')
        Get-Content -Raw (Join-Path $tdir 'x-a') | Should -Be 'a file'
        Get-SkillLinkTarget -Path (Join-Path $tdir 'x-b') | Should -Be (Join-Path $elsewhere 'gone')
    }

    It 'falls back to recognition with a corrupt record and removes nothing unrecognized' {
        Invoke-Sync $target $repo | Out-Null
        New-Skill $tdir 'mine'
        [IO.File]::WriteAllText((Join-Path $tdir '.killer-skills.json'), '{')
        Remove-Item -LiteralPath (Join-Path $repo 'y-c') -Recurse -Force
        $r = Invoke-Sync $target $repo
        @($r.Plan | Where-Object Kind -eq 'note').Count | Should -Be 1
        Get-Kinds ($r.Plan | Where-Object Kind -ne 'note') | Should -Be @('remove y-c')
        Test-Path -LiteralPath (Join-Path $tdir 'mine/SKILL.md') | Should -BeTrue
    }

    It 'relinks links recorded under an old repo path' {
        Invoke-Sync $target $repo | Out-Null
        $moved = Join-Path (Split-Path $repo -Parent) ('repo B ' + [guid]::NewGuid().ToString('n'))
        Move-Item -LiteralPath $repo -Destination $moved
        $r = Invoke-Sync $target $moved
        (Get-Kinds $r.Plan | Sort-Object) | Should -Be @('relink x-a', 'relink x-b', 'relink y-c')
        Get-Content -Raw (Join-Path $tdir 'x-a/SKILL.md') | Should -Match 'Body of x-a'
    }

    It 'never deletes a real folder that replaced one of our links (uninstall)' {
        Invoke-Sync $target $repo | Out-Null
        Remove-SkillLink -Path (Join-Path $tdir 'x-a')
        New-Skill $tdir 'x-a' -Description 'my own now'
        $r = Invoke-Sync $target $repo -Uninstall
        ($r.Plan | Where-Object Name -eq 'x-a').Kind | Should -Be 'forget'
        Get-Content -Raw (Join-Path $tdir 'x-a/SKILL.md') | Should -Match 'my own now'
        (Get-Content -Raw (Join-Path $tdir '.killer-skills.json') | ConvertFrom-Json).skills.PSObject.Properties.Name | Should -Not -Contain 'x-a'
    }

    It 'never deletes a real folder that replaced one of our links (skill removed upstream)' {
        Invoke-Sync $target $repo | Out-Null
        Remove-SkillLink -Path (Join-Path $tdir 'x-a')
        New-Skill $tdir 'x-a' -Description 'my own now'
        Remove-Item -LiteralPath (Join-Path $repo 'fam/x-a') -Recurse -Force
        Invoke-Sync $target $repo | Out-Null
        Get-Content -Raw (Join-Path $tdir 'x-a/SKILL.md') | Should -Match 'my own now'
    }

    It 'never deletes a real folder that replaced one of our links (mode change)' {
        Invoke-Sync $target $repo | Out-Null
        Remove-SkillLink -Path (Join-Path $tdir 'x-a')
        New-Skill $tdir 'x-a' -Description 'my own now'
        Invoke-Sync (New-Target $tdir 'copy') $repo | Out-Null
        Get-Content -Raw (Join-Path $tdir 'x-a/SKILL.md') | Should -Match 'my own now'
    }

    It 'never deletes a folder without our marker that a copy record names' {
        $t = New-Target $tdir 'copy'
        Invoke-Sync $t $repo | Out-Null
        Remove-Item -LiteralPath (Join-Path $tdir 'x-a') -Recurse -Force
        New-Skill $tdir 'x-a' -Description 'my own now'
        Invoke-Sync $t $repo -Uninstall | Out-Null
        Get-Content -Raw (Join-Path $tdir 'x-a/SKILL.md') | Should -Match 'my own now'
    }

    It 'treats a record whose names escape the target as unreadable' {
        $parent = Split-Path $tdir -Parent
        New-Skill $parent 'precious'
        $json = @{ version = 1; repo = $repo; skills = @{ '../precious' = @{ mode = 'copy'; source = 'x'; hash = $null } } } | ConvertTo-Json -Depth 4
        [IO.File]::WriteAllText((Join-Path $tdir '.killer-skills.json'), $json)
        (Read-InstallRecord -TargetPath $tdir).Ok | Should -BeFalse
        Invoke-Sync $target $repo -Uninstall | Out-Null
        Test-Path -LiteralPath (Join-Path $parent 'precious/SKILL.md') | Should -BeTrue
    }

    It 'treats a record whose repo is a filesystem root as unreadable' {
        $json = @{ version = 1; repo = [IO.Path]::GetPathRoot($tdir); skills = @{} } | ConvertTo-Json
        [IO.File]::WriteAllText((Join-Path $tdir '.killer-skills.json'), $json)
        (Read-InstallRecord -TargetPath $tdir).Ok | Should -BeFalse
    }

    It 'backs up a foreign link with -Adopt instead of dropping it' {
        $elsewhere = New-TestRoot 'elsewhere'
        New-Skill $elsewhere 'theirs'
        New-SkillLink -Path (Join-Path $tdir 'x-a') -Target (Join-Path $elsewhere 'theirs')
        Invoke-Sync $target $repo -Adopt | Out-Null
        $backups = @(Get-ChildItem -LiteralPath (Join-Path (Split-Path $tdir -Parent) '.killer-skills-backup') -Recurse -Force | Where-Object Name -eq 'x-a')
        $backups.Count | Should -Be 1
        Get-SkillLinkTarget -Path $backups[0].FullName | Should -Be (Join-Path $elsewhere 'theirs')
        Test-Path -LiteralPath (Join-Path $elsewhere 'theirs/SKILL.md') | Should -BeTrue
        Get-SkillLinkTarget -Path (Join-Path $tdir 'x-a') | Should -Be (Join-Path $repo 'fam/x-a')
    }

    It 'warns about references to siblings not installed in a target' {
        New-TestFile (Join-Path $repo 'fam/x-a/ref.md') 'see ../x-b/x.md and ../../y-c/z.md'
        $t = New-Target $tdir 'link' @('x-b')
        $all = Get-RepoSkills -Root $repo
        $w = @(Find-MissingSiblings -Skills (Get-Valid $repo) -AllSkills $all -Target $t)
        $w.Count | Should -Be 1
        $w[0] | Should -Be "claude: x-a references 'x-b', which is not installed there"
    }

    It 'notes skills that a plugin also provides' {
        $plugins = New-TestRoot 'plugins dir'
        New-Skill $plugins 'superpowers/skills/brainstorming'
        $ours = [pscustomobject]@{ Name = 'superpowers-brainstorming'; UpstreamName = 'brainstorming' }
        $other = [pscustomobject]@{ Name = 'y-c'; UpstreamName = $null }
        Find-PluginOverlap -Skills @($ours, $other) -PluginsDir $plugins | Should -Be @("superpowers-brainstorming (plugin skill 'brainstorming')")
    }
}
