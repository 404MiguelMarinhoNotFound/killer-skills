BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../tools/KillerSkills.Naming.psm1') -Force

    function New-TestFile([string]$Path, [string]$Text) {
        $dir = Split-Path -Parent $Path
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding($false)))
    }
}

Describe 'Naming' {
    BeforeEach {
        $script:root = Join-Path $TestDrive ("work dir " + [guid]::NewGuid().ToString('n'))
        New-Item -ItemType Directory -Path $script:root | Out-Null
    }

    Context 'Get-TopSkillFolders' {
        It 'returns only top-most, non-hidden skills' {
            New-TestFile (Join-Path $root 'f/a/SKILL.md') "---`nname: a`n---`n"
            New-TestFile (Join-Path $root 'f/a/sub/SKILL.md') "---`nname: sub`n---`n"
            New-TestFile (Join-Path $root '.h/b/SKILL.md') "---`nname: b`n---`n"
            $found = @(Get-TopSkillFolders -Root $root)
            $found.Count | Should -Be 1
            $found[0] | Should -Be (Join-Path $root 'f/a')
        }
        It 'returns the root alone with -IncludeRoot when it holds SKILL.md' {
            New-TestFile (Join-Path $root 'SKILL.md') "---`nname: r`n---`n"
            New-TestFile (Join-Path $root 'x/SKILL.md') "---`nname: x`n---`n"
            $found = @(Get-TopSkillFolders -Root $root -IncludeRoot)
            $found.Count | Should -Be 1
            $found[0] | Should -Be $root
        }
        It 'never returns the root without -IncludeRoot' {
            New-TestFile (Join-Path $root 'SKILL.md') "---`nname: r`n---`n"
            New-TestFile (Join-Path $root 'x/SKILL.md') "---`nname: x`n---`n"
            $found = @(Get-TopSkillFolders -Root $root)
            $found | Should -Be @((Join-Path $root 'x'))
        }
    }

    Context 'Get-LabeledName' {
        It '<label> + <up> gives <want>' -ForEach @(
            @{ label = 'superpowers'; up = 'brainstorming'; want = 'superpowers-brainstorming' }
            @{ label = 'superpowers'; up = 'using-superpowers'; want = 'using-superpowers' }
            @{ label = 'gsap'; up = 'gsap-core'; want = 'gsap-core' }
            @{ label = 'databricks'; up = 'databricks-jobs'; want = 'databricks-jobs' }
            @{ label = 'cloudflare'; up = 'cf-cli'; want = 'cloudflare-cf-cli' }
            @{ label = 'taste'; up = 'gpt-taste'; want = 'gpt-taste' }
            @{ label = 'taste'; up = 'minimalist-ui'; want = 'taste-minimalist-ui' }
            @{ label = 'emil'; up = 'animate'; want = 'emil-animate' }
            @{ label = 'claude-bootstrap'; up = 'pwa-development'; want = 'claude-bootstrap-pwa-development' }
            @{ label = 'claude-bootstrap'; up = 'claude-bootstrap-x'; want = 'claude-bootstrap-x' }
            @{ label = ''; up = 'humanizer'; want = 'humanizer' }
        ) {
            Get-LabeledName -Label $label -UpstreamName $up | Should -Be $want
        }
    }

    Context 'Get-SkillFrontmatter' {
        It 'joins a |- block description with newlines' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: s`ndescription: |-`n  line one`n  line two`n  line three`nlicense: MIT`n---`nbody`n"
            $fm = Get-SkillFrontmatter -Path $p
            $fm.Description | Should -Be "line one`nline two`nline three"
        }
        It 'joins a > block description with spaces' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: s`ndescription: >`n  a`n  b`n---`n"
            (Get-SkillFrontmatter -Path $p).Description | Should -Be 'a b'
        }
        It 'unquotes a quoted name' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: `"x`"`ndescription: 'Does x.'`n---`n"
            $fm = Get-SkillFrontmatter -Path $p
            $fm.Name | Should -Be 'x'
            $fm.Description | Should -Be 'Does x.'
        }
        It 'returns a null name without frontmatter' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "# just a heading`n"
            (Get-SkillFrontmatter -Path $p).Name | Should -BeNullOrEmpty
        }
        It 'exposes metadata keys' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: s`nmetadata:`n  version: `"0.3.1`"`n  ks-upstream-name: up`n---`n"
            $fm = Get-SkillFrontmatter -Path $p
            $fm.Metadata['ks-upstream-name'] | Should -Be 'up'
            $fm.Metadata['version'] | Should -Be '0.3.1'
        }
        It 'reads a file with a BOM' {
            $p = Join-Path $root 's/SKILL.md'
            New-Item -ItemType Directory -Path (Split-Path $p) -Force | Out-Null
            [IO.File]::WriteAllText($p, "---`nname: bom`n---`n", (New-Object Text.UTF8Encoding($true)))
            (Get-SkillFrontmatter -Path $p).Name | Should -Be 'bom'
        }
    }

    Context 'Set-SkillName' {
        It 'changes only the frontmatter name' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: old`ndescription: d`n---`nname: keep`n"
            Set-SkillName -Path $p -Name 'new-name'
            $text = [IO.File]::ReadAllText($p)
            $text | Should -Be "---`nname: new-name`ndescription: d`n---`nname: keep`n"
        }
    }

    Context 'Set-SkillProvenance' {
        It 'adds keys under an existing metadata block and keeps upstream keys' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: s`nmetadata:`n  version: `"0.3.1`"`nparent: core`n---`nbody`n"
            Set-SkillProvenance -Path $p -Source 'https://x/r.git#skills' -UpstreamName 'up' -Commit 'abc123'
            $text = [IO.File]::ReadAllText($p)
            $text | Should -Match ([regex]::Escape("  version: `"0.3.1`""))
            $text | Should -Match '  ks-via: killer-skills'
            $text | Should -Match '  ks-commit: abc123'
            $text | Should -Match "parent: core`n---`nbody"
        }
        It 'is idempotent' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: s`nmetadata:`n  version: 1`n---`n"
            Set-SkillProvenance -Path $p -Source 's' -UpstreamName 'up' -Commit 'c1'
            Set-SkillProvenance -Path $p -Source 's' -UpstreamName 'up' -Commit 'c2'
            $text = [IO.File]::ReadAllText($p)
            ([regex]::Matches($text, 'ks-commit:')).Count | Should -Be 1
            $text | Should -Match 'ks-commit: c2'
        }
        It 'adds a metadata block when there is none' {
            $p = Join-Path $root 's/SKILL.md'
            New-TestFile $p "---`nname: s`ndescription: d`n---`nbody`n"
            Set-SkillProvenance -Path $p -Source 's' -UpstreamName 'up' -Commit 'c1'
            $text = [IO.File]::ReadAllText($p)
            $text | Should -Match "description: d`nmetadata:`n  ks-source: s`n  ks-upstream-name: up`n  ks-commit: c1`n  ks-via: killer-skills`n---`nbody"
            (Get-SkillFrontmatter -Path $p).Metadata['ks-upstream-name'] | Should -Be 'up'
        }
    }

    Context 'Update-SiblingReferences' {
        BeforeEach {
            $script:map = @{ 'retro' = 'mattpocock-retro'; 'grill-me' = 'mattpocock-grill-me' }
        }
        It 'rewrites <from> to <to>' -ForEach @(
            @{ from = 'see `../retro/SKILL.md` first'; to = 'see `../mattpocock-retro/SKILL.md` first' }
            @{ from = 'run /grill-me now'; to = 'run /mattpocock-grill-me now' }
            @{ from = 'use `grill-me` here'; to = 'use `mattpocock-grill-me` here' }
            @{ from = 'a retrospective'; to = 'a retrospective' }
            @{ from = 'run /grill-me-later'; to = 'run /grill-me-later' }
            @{ from = 'see ../../retro/x.md'; to = 'see ../../mattpocock-retro/x.md' }
            @{ from = '[retro](../retro)'; to = '[retro](../mattpocock-retro)' }
        ) {
            $p = Join-Path $root 'a/SKILL.md'
            New-TestFile $p $from
            Update-SiblingReferences -Root $root -Map $map | Out-Null
            [IO.File]::ReadAllText($p) | Should -Be $to
        }
        It 'rewrites a frontmatter parent line' {
            $p = Join-Path $root 'a/SKILL.md'
            New-TestFile $p "---`nname: a`nparent: retro`n---`n"
            Update-SiblingReferences -Root $root -Map $map | Out-Null
            [IO.File]::ReadAllText($p) | Should -Match 'parent: mattpocock-retro'
        }
        It 'counts changed files and leaves unchanged files alone' {
            New-TestFile (Join-Path $root 'a/SKILL.md') 'run /grill-me'
            New-TestFile (Join-Path $root 'b/notes.md') 'nothing here'
            Update-SiblingReferences -Root $root -Map $map | Should -Be 1
        }
    }
}
