# Pull every upstream skill listed in sources.json into this repo.
# Runs on Windows PowerShell 5.1 and PowerShell 7+ (Windows, macOS, Linux).
#   ./pull.ps1                          pull every entry
#   ./pull.ps1 cloudflare               one entry
#   ./pull.ps1 ui-ux/ui-ux-motion-gsap  a nested entry
#   ./pull.ps1 ui-ux                    every entry under ui-ux/
#   ./pull.ps1 -NoInstall ...           pull without syncing agent skills folders afterwards
#
# sources.json
#   "skills": { "<dest folder>": { "repo", "subdir", "label", "flatten" | "files" | "copy", "exclude", "names", "license" } }
#       The key is the destination folder, relative to this script.
#       "label": the source's recognizable name (e.g. "superpowers"). Every skill is named
#           "<label>-<upstream name>", unless the label is already a word of that name
#           (gsap-core stays gsap-core). Folder and frontmatter name: are both set to it,
#           references between sibling skills are rewritten, and provenance is written
#           under metadata: as ks-source, ks-upstream-name, ks-commit, ks-via.
#           An entry that is a single skill must have a key whose last part is that name.
#       "flatten": true moves every SKILL.md folder under subdir up into the destination.
#       "exclude": names directly under subdir to leave out (e.g. ".legacy").
#       "names": "frontmatter": take the upstream name from the name: in each SKILL.md
#           instead of the upstream folder name.
#       "license": a file path relative to the upstream repo root (e.g. "LICENSE"),
#           copied into the destination folder, for licences that sit outside subdir.
#   "local":  [ "<folder>", ... ]
#       Skills written in this repo. A pull never creates, replaces or deletes
#       anything at, above or below these paths, and an entry that would is refused.
#
# Each successful pull records its upstream commit and its upstream -> final skill
# names in sources.lock.json. After a pull, install.ps1 (if present) syncs the
# agent skills folders, unless -NoInstall is given.
# KILLER_SKILLS_PULL_REPO_ROOT, when set, is used as the repo root (for tests).

param(
    [switch]$NoInstall,
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Name
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = $scriptDir
if ($env:KILLER_SKILLS_PULL_REPO_ROOT) { $root = [IO.Path]::GetFullPath($env:KILLER_SKILLS_PULL_REPO_ROOT) }
Import-Module (Join-Path $scriptDir "tools/KillerSkills.Naming.psm1") -Force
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
        if ($entry.Value.PSObject.Properties.Name -contains "prefix") {
            throw "'$key': ""prefix"" is replaced by ""label"" and ""flatten"""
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
            Label  = [string]$entry.Value.label
            Flatten = [bool]$entry.Value.flatten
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

# Name every skill of a freshly laid out entry "<label>-<upstream name>", fix
# references between its skills, and stamp provenance. Returns upstream -> final.
function Set-EntryNames {
    param($Source, [string]$Commit)

    $dest = [IO.Path]::GetFullPath($Source.Dest)
    $folders = @(Get-TopSkillFolders -Root $dest -IncludeRoot)
    $plan = @()
    foreach ($folder in $folders) {
        $fm = Get-SkillFrontmatter -Path (Join-Path $folder "SKILL.md")
        $upstream = $fm.Name
        if (-not $upstream) { $upstream = Split-Path $folder -Leaf }
        $final = Get-LabeledName -Label $Source.Label -UpstreamName $upstream
        $plan += @{ Folder = $folder; Upstream = $upstream; Final = $final }
    }

    if ($folders.Count -eq 1 -and $folders[0] -eq $dest) {
        $leaf = Split-Path $Source.Key -Leaf
        $final = $plan[0].Final
        if ($leaf -ne $final) {
            $parent = Split-Path $Source.Key -Parent
            $want = $final
            if ($parent) { $want = ($parent -replace "\\", "/") + "/" + $final }
            throw "'$($Source.Key)': this entry is a single skill named '$final'; rename the key to '$want'"
        }
    }
    else {
        foreach ($item in $plan) {
            $target = Join-Path (Split-Path $item.Folder -Parent) $item.Final
            if ($target -ne $item.Folder) {
                if (Test-Path -LiteralPath $target) { throw "duplicate folder name $($item.Final)" }
                Move-Item -LiteralPath $item.Folder -Destination $target
                $item.Folder = $target
            }
        }
    }

    $map = @{}
    foreach ($item in $plan) { $map[$item.Upstream] = $item.Final }
    $provenance = $Source.Repo
    if ($Source.Subdir) { $provenance = "$provenance#$($Source.Subdir)" }
    foreach ($item in $plan) {
        Set-SkillName -Path (Join-Path $item.Folder "SKILL.md") -Name $item.Final
    }
    Update-SiblingReferences -Root $dest -Map $map | Out-Null
    foreach ($item in $plan) {
        Set-SkillProvenance -Path (Join-Path $item.Folder "SKILL.md") -Source $provenance -UpstreamName $item.Upstream -Commit $Commit
    }

    $names = [ordered]@{}
    foreach ($k in ($map.Keys | Sort-Object)) { $names[$k] = $map[$k] }
    return $names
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
        elseif ($Source.Flatten) {
            $skillFiles = @(Get-ChildItem -LiteralPath $from -Recurse -Filter SKILL.md -File)
            if ($skillFiles.Count -eq 0) {
                throw "no SKILL.md files to flatten"
            }
            foreach ($skillFile in $skillFiles) {
                $folderName = $skillFile.Directory.Name
                if ($Source.Names -eq "frontmatter") {
                    $fm = Get-FrontmatterName $skillFile.FullName
                    if (-not $fm) { throw "no name: in $($skillFile.FullName)" }
                    $folderName = $fm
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

        $names = Set-EntryNames $Source $commit

        $count = @(Get-ChildItem -LiteralPath $Source.Dest -Force | Where-Object { $_.Name -ne ".git" }).Count
        $label = $Source.Key
        if ($Source.Subdir) { $label = "$label <- $($Source.Subdir)" }
        Write-Host "$label $($commit.Substring(0, 7)) ($count items)"

        return [ordered]@{ repo = $Source.Repo; subdir = $Source.Subdir; commit = $commit; pulled = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd"); names = $names }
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

$installer = Join-Path $scriptDir "install.ps1"
if (-not $NoInstall -and (Test-Path -LiteralPath $installer)) {
    Write-Host ""
    Write-Host "Syncing agent skills folders..."
    & $installer -RepoRoot $root
}
