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
