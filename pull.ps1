# Pull every upstream skill listed in sources.json into this repo.
# Runs on Windows PowerShell 5.1 and PowerShell 7+ (Windows, macOS, Linux).
#   ./pull.ps1                          pull every entry
#   ./pull.ps1 cloudflare               one entry
#   ./pull.ps1 ui-ux/ui-ux-motion-gsap  a nested entry
#   ./pull.ps1 ui-ux                    every entry under ui-ux/
#
# sources.json
#   "skills": { "<dest folder>": { "repo", "subdir", "prefix" | "files" | "copy", "exclude", "names", "license" } }
#       The key is the destination folder, relative to this script.
#       "exclude": names directly under subdir to leave out (e.g. ".legacy").
#       "names": "frontmatter" (with "prefix"): name each skill folder after the
#           name: in its SKILL.md instead of the upstream folder name.
#       "license": a file path relative to the upstream repo root (e.g. "LICENSE"),
#           copied into the destination folder, for licences that sit outside subdir.
#   "local":  [ "<folder>", ... ]
#       Skills written in this repo. A pull never creates, replaces or deletes
#       anything at, above or below these paths, and an entry that would is refused.
#
# Each successful pull records its upstream commit in sources.lock.json.

param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Name
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$configPath = Join-Path $root "sources.json"
$lockPath = Join-Path $root "sources.lock.json"

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git is not on PATH"
}
if (-not (Test-Path -LiteralPath $configPath)) {
    throw "missing $configPath"
}

$config = Get-Content -Raw -Encoding UTF8 -LiteralPath $configPath | ConvertFrom-Json
$local = @()
if ($config.local) { $local = @($config.local | ForEach-Object { ([string]$_).Trim("/") }) }

# The repo this script lives in: an entry must never pull from it, or a pull
# would replace work in progress with whatever is on GitHub.
$selfRepo = $null
try {
    $selfRepo = (& git -C $root remote get-url origin 2>$null)
} catch { }

function Get-RepoId([string]$Url) {
    if (-not $Url) { return "" }
    return ($Url.Trim() -replace "\.git$", "" -replace "^.*github\.com[:/]", "").ToLowerInvariant()
}

function Test-Overlap([string]$A, [string]$B) {
    return ($A -eq $B) -or $A.StartsWith("$B/") -or $B.StartsWith("$A/")
}

function Get-FrontmatterName([string]$Path) {
    $text = Get-Content -Raw -Encoding UTF8 -LiteralPath $Path
    $m = [regex]::Match($text, '(?s)^\uFEFF?---\s*\r?\n(.*?)\r?\n---')
    if (-not $m.Success) { return $null }
    $n = [regex]::Match($m.Groups[1].Value, '(?m)^name:\s*["'']?([^"''\r\n]+?)["'']?\s*$')
    if (-not $n.Success) { return $null }
    $name = $n.Groups[1].Value.Trim()
    if ($name -notmatch '^[A-Za-z0-9._-]+$') { throw "unsafe skill name '$name' in $Path" }
    return $name
}

function Invoke-Git {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    & git @GitArgs
    if ($LASTEXITCODE -ne 0) {
        throw "git $($GitArgs -join ' ') failed"
    }
}

function Get-PullPlan {
    $plan = @()
    foreach ($entry in $config.skills.PSObject.Properties) {
        $key = $entry.Name.Trim("/")
        $repo = [string]$entry.Value.repo
        if (-not $repo) {
            throw "$key is missing repo"
        }
        foreach ($own in $local) {
            if (Test-Overlap $key $own) {
                throw "'$key' overlaps the local skill '$own'. Local skills are maintained here; remove the entry or the local listing."
            }
        }
        if ($selfRepo -and (Get-RepoId $repo) -eq (Get-RepoId $selfRepo)) {
            throw "'$key' pulls from this repo itself. Skills written here belong in the local list, not in skills."
        }
        $files = @()
        if ($entry.Value.files) {
            $files = @($entry.Value.files | ForEach-Object { [string]$_ })
        }
        $exclude = @()
        if ($entry.Value.exclude) {
            $exclude = @($entry.Value.exclude | ForEach-Object { [string]$_ })
        }
        $copy = @()
        if ($entry.Value.copy) {
            $copy = @($entry.Value.copy | ForEach-Object { @{ From = [string]$_.from; To = [string]$_.to } })
        }
        $plan += @{
            Key    = $key
            Repo   = $repo
            Subdir = [string]$entry.Value.subdir
            Prefix = [string]$entry.Value.prefix
            Names  = [string]$entry.Value.names
            License = [string]$entry.Value.license
            Files  = $files
            Copy   = $copy
            Exclude = $exclude
            Dest   = Join-Path $root $key
        }
    }
    return $plan
}

function Select-PullPlan {
    param($Plan, $Name)

    if (-not $Name) {
        return $Plan
    }

    $selected = @()
    $unknown = @()
    foreach ($token in $Name) {
        $token = $token.Trim("/")
        $hits = @($Plan | Where-Object { $_.Key -eq $token -or $_.Key.StartsWith("$token/") })
        if ($hits.Count -eq 0) {
            $unknown += $token
        }
        else {
            $selected += $hits
        }
    }

    if ($unknown.Count -gt 0) {
        $known = @($Plan | ForEach-Object { $_.Key })
        throw "unknown: $($unknown -join ', '). Known: $($known -join ', ')"
    }
    return $selected
}

function Read-Lock {
    $lock = [ordered]@{}
    if (Test-Path -LiteralPath $lockPath) {
        $data = Get-Content -Raw -Encoding UTF8 -LiteralPath $lockPath | ConvertFrom-Json
        foreach ($p in $data.PSObject.Properties) { $lock[$p.Name] = $p.Value }
    }
    return $lock
}

function Write-Lock($Lock) {
    $sorted = [ordered]@{}
    foreach ($k in ($Lock.Keys | Sort-Object)) { $sorted[$k] = $Lock[$k] }
    $json = ($sorted | ConvertTo-Json -Depth 5) -replace "`r`n", "`n"
    [System.IO.File]::WriteAllText($lockPath, $json + "`n", (New-Object System.Text.UTF8Encoding($false)))
}

function Sync-Source {
    param($Source)

    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("pull-" + ($Source.Key -replace "/", "-") + "-" + [guid]::NewGuid().ToString("n"))

    try {
        if ($Source.Subdir) {
            Invoke-Git clone --quiet --depth 1 --filter=blob:none --sparse $Source.Repo $tmp
            Invoke-Git -C $tmp sparse-checkout set $Source.Subdir
            $from = Join-Path $tmp $Source.Subdir
        }
        else {
            Invoke-Git clone --quiet --depth 1 $Source.Repo $tmp
            $from = $tmp
        }

        if (-not (Test-Path -LiteralPath $from)) {
            throw "path missing after checkout"
        }
        foreach ($skip in $Source.Exclude) {
            $skipPath = Join-Path $from $skip
            if (-not (Test-Path -LiteralPath $skipPath)) {
                throw "exclude '$skip' not found under $($Source.Subdir)"
            }
            Remove-Item -LiteralPath $skipPath -Recurse -Force
        }

        $commit = (& git -C $tmp rev-parse HEAD).Trim()
        if ($LASTEXITCODE -ne 0 -or -not $commit) {
            throw "could not read commit"
        }

        if (Test-Path -LiteralPath $Source.Dest) {
            Remove-Item -LiteralPath $Source.Dest -Recurse -Force
        }
        New-Item -ItemType Directory -Path $Source.Dest -Force | Out-Null

        if ($Source.Copy.Count -gt 0) {
            # "copy": [{from, to}] paths relative to subdir; keeps folders and allows renaming (e.g. skill-agents.md -> SKILL.md)
            foreach ($map in $Source.Copy) {
                $src = Join-Path $from $map.From
                if (-not (Test-Path -LiteralPath $src)) {
                    throw "missing $($map.From)"
                }
                $dst = Join-Path $Source.Dest $map.To
                $dstParent = Split-Path $dst -Parent
                if (-not (Test-Path -LiteralPath $dstParent)) {
                    New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
                }
                Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
            }
        }
        elseif ($Source.Files.Count -gt 0) {
            $used = @{}
            foreach ($rel in $Source.Files) {
                $src = Join-Path $from $rel
                if (-not (Test-Path -LiteralPath $src)) {
                    throw "missing $rel"
                }
                $leaf = Split-Path $rel -Leaf
                if ($used.ContainsKey($leaf)) {
                    $parent = Split-Path (Split-Path $rel -Parent) -Leaf
                    $leaf = "$parent-$leaf"
                }
                $used[$leaf] = $true
                Copy-Item -LiteralPath $src -Destination (Join-Path $Source.Dest $leaf)
            }
        }
        elseif ($Source.Prefix) {
            $skillFiles = @(Get-ChildItem -LiteralPath $from -Recurse -Filter SKILL.md -File)
            if ($skillFiles.Count -eq 0) {
                throw "no SKILL.md files to prefix"
            }
            foreach ($skillFile in $skillFiles) {
                $folderName = $skillFile.Directory.Name
                if ($Source.Names -eq "frontmatter") {
                    $fm = Get-FrontmatterName $skillFile.FullName
                    if (-not $fm) { throw "no name: in $($skillFile.FullName)" }
                    $folderName = $fm
                }
                if (-not $folderName.StartsWith($Source.Prefix)) {
                    $folderName = $Source.Prefix + $folderName
                }
                $target = Join-Path $Source.Dest $folderName
                if (Test-Path -LiteralPath $target) {
                    throw "duplicate folder name $folderName"
                }
                Move-Item -LiteralPath $skillFile.Directory.FullName -Destination $target
            }
        }
        else {
            Get-ChildItem -LiteralPath $from -Force | Where-Object { $_.Name -ne ".git" } | ForEach-Object {
                Move-Item -LiteralPath $_.FullName -Destination $Source.Dest
            }
        }

        if ($Source.License) {
            # Sparse checkouts keep the repo root's files, so a root LICENSE is there.
            $licenseSrc = Join-Path $tmp $Source.License
            if (-not (Test-Path -LiteralPath $licenseSrc -PathType Leaf)) {
                throw "license file '$($Source.License)' not found at the repo root"
            }
            Copy-Item -LiteralPath $licenseSrc -Destination (Join-Path $Source.Dest (Split-Path $Source.License -Leaf)) -Force
        }

        $count = @(Get-ChildItem -LiteralPath $Source.Dest -Force | Where-Object { $_.Name -ne ".git" }).Count
        $label = $Source.Key
        if ($Source.Subdir) { $label = "$label <- $($Source.Subdir)" }
        Write-Host "$label $($commit.Substring(0, 7)) ($count items)"

        return [ordered]@{ repo = $Source.Repo; subdir = $Source.Subdir; commit = $commit; pulled = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd") }
    }
    finally {
        if (Test-Path -LiteralPath $tmp) {
            Remove-Item -LiteralPath $tmp -Recurse -Force
        }
    }
}

$plan = Select-PullPlan (Get-PullPlan) $Name
$lock = Read-Lock
$failures = @()
foreach ($source in $plan) {
    try {
        $lock[$source.Key] = Sync-Source $source
        Write-Lock $lock
    }
    catch {
        $message = "$($source.Key): $($_.Exception.Message)"
        $failures += $message
        Write-Host "FAILED $message"
    }
}

# Drop lock entries whose source was removed from sources.json.
$keys = @($config.skills.PSObject.Properties | ForEach-Object { $_.Name.Trim("/") })
foreach ($k in @($lock.Keys)) {
    if ($keys -notcontains $k) { $lock.Remove($k) }
}
Write-Lock $lock

# The UI-UX router is written by hand over pulled skills: say when a pull left it behind.
$routerCheck = Join-Path $root "ui-ux-router/scripts/check_index.py"
$python = @("python3", "python") | Where-Object { Get-Command $_ -ErrorAction SilentlyContinue } | Select-Object -First 1
if ((Test-Path -LiteralPath $routerCheck) -and $python) {
    Write-Host ""
    Write-Host "Checking the UI-UX router against the pulled skills..."
    & $python $routerCheck
    if ($LASTEXITCODE -ne 0) {
        Write-Host "WARNING: the UI-UX router is out of step with the skills (see above). Update ui-ux-router before committing."
    }
}

if ($failures.Count -gt 0) {
    throw ($failures -join [Environment]::NewLine)
}
