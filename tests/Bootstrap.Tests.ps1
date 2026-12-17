BeforeAll {
    $script:Bootstrap = Join-Path $PSScriptRoot '../bootstrap.ps1'
    $script:Utf8 = New-Object Text.UTF8Encoding($false)

    function New-TestFile([string]$Path, [string]$Text) {
        $dir = Split-Path -Parent $Path
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        [IO.File]::WriteAllText($Path, $Text, $script:Utf8)
    }
    function Invoke-TestGit([string]$Dir, [string[]]$GitArgs) {
        $out = & git -c user.name=t -c user.email=t@t -c init.defaultBranch=main -C $Dir @GitArgs 2>&1
        if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' '): $out" }
        return $out
    }
    # A stub install.ps1 that records how it was called.
    $script:Stub = @'
param([switch]$WhatIf, [switch]$InstallHook, [string]$HomeDir)
$log = Join-Path $HomeDir 'install-calls.txt'
Add-Content -LiteralPath $log -Value ("called WhatIf=$WhatIf InstallHook=$InstallHook")
Write-Output 'stub install ran'
exit 0
'@
    function Invoke-Bootstrap([string[]]$BArgs) {
        $out = & pwsh -NoProfile -File $script:Bootstrap @BArgs 2>&1
        return [pscustomobject]@{ Code = $LASTEXITCODE; Out = (($out | ForEach-Object { "$_" }) -join "`n") }
    }
}

Describe 'bootstrap.ps1' {
    BeforeEach {
        $base = Join-Path $TestDrive ('boot ' + [guid]::NewGuid().ToString('n'))
        $script:work = Join-Path $base 'work tree'
        $script:bare = Join-Path $base 'origin.git'
        $script:homeDir = Join-Path $base 'home dir'
        $script:dir = Join-Path $homeDir '.killer-skills'
        New-Item -ItemType Directory -Path $work, $homeDir -Force | Out-Null
        Invoke-TestGit $work @('init', '-q') | Out-Null
        New-TestFile (Join-Path $work 'install.ps1') $Stub
        Invoke-TestGit $work @('add', '-A') | Out-Null
        Invoke-TestGit $work @('commit', '-q', '-m', 'one') | Out-Null
        & git clone -q --bare $work $bare 2>&1 | Out-Null
        $script:url = (New-Object Uri $bare).AbsoluteUri
    }

    It 'clones and runs the install on a fresh machine' {
        $r = Invoke-Bootstrap @('-Repo', $url, '-HomeDir', $homeDir, '-NoHook')
        $r.Code | Should -Be 0 -Because $r.Out
        Test-Path (Join-Path $dir '.git') | Should -BeTrue
        Get-Content (Join-Path $homeDir 'install-calls.txt') | Should -Be @('called WhatIf=False InstallHook=False')
        $r.Out | Should -Match "killer-skills ready: .*\.killer-skills at [0-9a-f]{7}"
    }

    It 'pulls on a re-run' {
        Invoke-Bootstrap @('-Repo', $url, '-HomeDir', $homeDir, '-NoHook') | Out-Null
        New-TestFile (Join-Path $work 'new.txt') 'x'
        Invoke-TestGit $work @('add', '-A') | Out-Null
        Invoke-TestGit $work @('commit', '-q', '-m', 'two') | Out-Null
        Invoke-TestGit $work @('push', '-q', $bare, 'main') | Out-Null
        $r = Invoke-Bootstrap @('-Repo', $url, '-HomeDir', $homeDir, '-NoHook')
        $r.Code | Should -Be 0 -Because $r.Out
        $head = (Invoke-TestGit $dir @('rev-parse', 'HEAD') | Select-Object -First 1).Trim()
        $want = (Invoke-TestGit $work @('rev-parse', 'HEAD') | Select-Object -First 1).Trim()
        $head | Should -Be $want
    }

    It 'refuses a folder that is not a clone' {
        New-TestFile (Join-Path $dir 'notes.txt') 'mine'
        $r = Invoke-Bootstrap @('-Repo', $url, '-HomeDir', $homeDir, '-NoHook')
        $r.Code | Should -Not -Be 0
        $r.Out | Should -Match 'exists and is not a clone of'
        Get-Content -Raw (Join-Path $dir 'notes.txt') | Should -Be 'mine'
    }

    It 'refuses a clone of a different repo' {
        $other = Join-Path $TestDrive ('other ' + [guid]::NewGuid().ToString('n'))
        New-Item -ItemType Directory -Path $other | Out-Null
        Invoke-TestGit $other @('init', '-q') | Out-Null
        & git clone -q $other $dir 2>&1 | Out-Null
        $r = Invoke-Bootstrap @('-Repo', $url, '-HomeDir', $homeDir, '-NoHook')
        $r.Code | Should -Not -Be 0
        $r.Out | Should -Match 'exists and is not a clone of'
    }

    It 'gives the friendly message for a folder with no origin when native errors are terminating' {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Invoke-TestGit $dir @('init', '-q') | Out-Null
        $cmd = "`$PSNativeCommandUseErrorActionPreference = `$true; & '$Bootstrap' -Repo '$url' -HomeDir '$homeDir' -NoHook"
        $out = (& pwsh -NoProfile -Command $cmd 2>&1) -join "`n"
        $out | Should -Match 'exists and is not a clone of'
    }

    It 'never prompts when not interactive and prints the hook hint' {
        $out = '' | & pwsh -NoProfile -File $Bootstrap -Repo $url -HomeDir $homeDir 2>&1
        $LASTEXITCODE | Should -Be 0
        ($out -join "`n") | Should -Match 'to sync after every git pull, run: .*install\.ps1 -InstallHook'
    }

    It 'installs the hook with -Hook' {
        $r = Invoke-Bootstrap @('-Repo', $url, '-HomeDir', $homeDir, '-Hook')
        $r.Code | Should -Be 0 -Because $r.Out
        Get-Content (Join-Path $homeDir 'install-calls.txt') | Should -Contain 'called WhatIf=False InstallHook=True'
    }

    It 'passes -WhatIf through' {
        $r = Invoke-Bootstrap @('-Repo', $url, '-HomeDir', $homeDir, '-NoHook', '-WhatIf')
        $r.Code | Should -Be 0 -Because $r.Out
        Get-Content (Join-Path $homeDir 'install-calls.txt') | Should -Be @('called WhatIf=True InstallHook=False')
    }

    It 'works as a script block, the way irm | iex runs it' {
        $sb = [scriptblock]::Create((Get-Content -Raw $Bootstrap))
        $out = & pwsh -NoProfile -Command { param($text, $u, $h) & ([scriptblock]::Create($text)) -Repo $u -HomeDir $h -NoHook } -args (Get-Content -Raw $Bootstrap), $url, $homeDir 2>&1
        $LASTEXITCODE | Should -Be 0
        Test-Path (Join-Path $dir '.git') | Should -BeTrue
    }
}
