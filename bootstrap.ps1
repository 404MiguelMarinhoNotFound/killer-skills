# Set up or update killer-skills in one command.
#
#   Windows:        irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1 | iex
#   macOS / Linux:  pwsh -c "irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1 | iex"
#
# It clones the repo to ~/.killer-skills (or pulls it if it is already there), runs
# install.ps1 to sync every detected agent skills folder, and offers the git hook that
# keeps them in sync after every pull. Run the same line again to update.
#
# With parameters (a fork, another folder, the hook without asking):
#   & ([scriptblock]::Create((irm <url-of-this-file>))) -Repo <your-fork-url> -Dir <path> -Hook
#
# Runs on Windows PowerShell 5.1 and PowerShell 7+. Never waits for input when the
# session is not interactive (for example when an AI agent runs it). Full guide: docs/install.md.

param(
    [string]$Repo = 'https://github.com/404MiguelMarinhoNotFound/killer-skills.git',
    [string]$Dir,
    [switch]$Hook,
    [switch]$NoHook,
    [switch]$WhatIf,
    [string]$HomeDir
)

function Invoke-KillerSkillsBootstrap {
    param([string]$Repo, [string]$Dir, [bool]$Hook, [bool]$NoHook, [bool]$WhatIf, [string]$HomeDir)

    # Every git result is checked through $LASTEXITCODE below. 'Continue' keeps git's
    # stderr from becoming a fatal error on Windows PowerShell 5.1.
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false
    if (-not $HomeDir) { $HomeDir = [Environment]::GetFolderPath('UserProfile') }
    if (-not $Dir) { $Dir = Join-Path $HomeDir '.killer-skills' }
    $Dir = [IO.Path]::GetFullPath($Dir)

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        throw 'git is not installed; install it and run this again'
    }

    function Get-RepoKey([string]$Url) {
        return ($Url.Trim().TrimEnd('/') -replace '\.git$', '').ToLowerInvariant()
    }

    if (-not (Test-Path -LiteralPath $Dir)) {
        Write-Output "cloning $Repo into $Dir"
        & git clone --quiet $Repo $Dir
        if ($LASTEXITCODE -ne 0) { throw "could not clone $Repo into $Dir" }
    }
    else {
        $origin = $null
        if (Test-Path -LiteralPath (Join-Path $Dir '.git')) {
            $origin = (& git -C $Dir remote get-url origin 2>$null)
            if ($LASTEXITCODE -ne 0) { $origin = $null }
        }
        if (-not $origin -or (Get-RepoKey ([string]$origin)) -ne (Get-RepoKey $Repo)) {
            throw "$Dir exists and is not a clone of $Repo; move it or pass -Dir"
        }
        Write-Output "updating $Dir"
        $out = & git -C $Dir pull --ff-only --quiet 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "could not update ${Dir}: $(($out | ForEach-Object { "$_" }) -join ' '); resolve it there and run this again"
        }
    }

    $ps = 'powershell'
    if (Get-Command pwsh -ErrorAction SilentlyContinue) { $ps = 'pwsh' }
    $installer = Join-Path $Dir 'install.ps1'
    $installArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $installer, '-HomeDir', $HomeDir)
    if ($WhatIf) { $installArgs += '-WhatIf' }
    & $ps @installArgs
    if ($LASTEXITCODE -ne 0) { throw "install.ps1 failed with exit code $LASTEXITCODE" }

    $hookCommand = "$ps $installer -InstallHook"
    $installHook = $false
    if ($Hook) { $installHook = $true }
    elseif (-not $NoHook) {
        $interactive = [Environment]::UserInteractive
        try { if ([Console]::IsInputRedirected) { $interactive = $false } } catch { $interactive = $false }
        if ($interactive) {
            $answer = Read-Host 'Sync skills automatically after every git pull? [Y/n]'
            $installHook = ($answer -eq '' -or $answer -match '^[Yy]')
        }
        else {
            Write-Output "to sync after every git pull, run: $hookCommand"
        }
    }
    if ($installHook -and -not $WhatIf) {
        & $ps -NoProfile -ExecutionPolicy Bypass -File $installer -InstallHook -HomeDir $HomeDir
        if ($LASTEXITCODE -ne 0) { throw "installing the git hook failed with exit code $LASTEXITCODE" }
    }

    $commit = (& git -C $Dir rev-parse --short=7 HEAD).Trim()
    Write-Output "killer-skills ready: $Dir at $commit"
}

# A function call (not exit) so that `irm ... | iex` never closes the caller's window.
Invoke-KillerSkillsBootstrap -Repo $Repo -Dir $Dir -Hook ([bool]$Hook) -NoHook ([bool]$NoHook) -WhatIf ([bool]$WhatIf) -HomeDir $HomeDir
