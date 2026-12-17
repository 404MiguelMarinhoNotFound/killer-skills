# Install killer-skills into agent folders: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rename every pulled skill to `<source label>-<skill>` at pull time, and add `install.ps1`. The installer links every skill in the repo into each detected agent folder (`~/.claude/skills`, `~/.agents/skills`), then keeps those folders in sync: adds, updates and removes skills, and never touches folders it didn't install.

**Architecture:** There are two PowerShell modules under `tools/`, one for naming and one for install, and two entry scripts:
- `pull.ps1` (existing) uses the naming module to rename skills, fix sibling references and stamp provenance metadata, and calls the installer when it finishes.
- `install.ps1` (new) discovers and checks skills, resolves targets from `targets.json` with auto-detection, works out a sync plan per target against a record file kept in that target, and applies it.

**Tech Stack:** PowerShell 5.1 and 7+, Pester 5 for tests, git, GitHub Actions for CI. Python 3 only for the existing `ui-ux-router/scripts/check_index.py`.

**Spec:** `docs/superpowers/specs/2026-12-17-install-design.md`

## Global Constraints

- Every `.ps1`/`.psm1` runs on Windows PowerShell 5.1 and PowerShell 7+. That rules out `??`, `?:`, `-Parallel` and `ForEach-Object -Parallel`, and the scripts must not depend on `$IsWindows` being defined (use `[Environment]::OSVersion.Platform` or `$env:OS -eq 'Windows_NT'`).
- Files are written as UTF-8 without BOM, with LF line endings (`.gitattributes` has `* text=auto eol=lf`). Use `[IO.File]::WriteAllText(path, text, (New-Object Text.UTF8Encoding($false)))`, as `pull.ps1` does.
- Skill name: matches `^[a-z0-9]+(-[a-z0-9]+)*$`, at most 64 characters, and equals its folder name.
- Description: present and 1–1024 characters, after a YAML block scalar (`|`, `|-`, `>`, `>-`) is joined. `anthropic/claude-api` currently fails this at 1077 characters. It is left out with a warning, and its text is not edited.
- Record file: `.killer-skills.json` in each target folder. Marker file: `.killer-skills` inside each **copied** skill. Backups: `<parent of target>/.killer-skills-backup/<yyyyMMdd-HHmmss>/<name>/`.
- Never use a recursive delete on a junction or symlink. Remove links only with `Remove-SkillLink` (Task 6).
- Provenance keys are written under frontmatter `metadata:` as `ks-source`, `ks-upstream-name`, `ks-commit` and `ks-via: killer-skills`. The `ks-` prefix is a plan decision: 81 upstream skills already have a `metadata:` block, so namespaced keys can't clobber an upstream key such as `source`.
- The default branch is `main`, read from `git symbolic-ref --short refs/remotes/origin/HEAD` with `main` as the fallback.
- Tests build every fixture in Pester's `TestDrive:` under a folder name **containing a space**. No `SKILL.md` fixture is ever committed, because the installer would find it.

## Review Focus

1. **A user folder with a space** (`C:\Users\First Last\.claude\skills`) must link, record and remove correctly. All fixtures use a path with a space, as above.
2. **An agent folder that doesn't exist yet** (fresh machine with Codex installed but no `~/.agents/skills`): it is created, not reported as an error. Test in Task 7: `Invoke-SyncPlan creates a missing target folder`.
3. **A foreign file or a dangling link with a skill's name** in the target: this is a conflict that gets skipped, not a crash and not a delete. Test in Task 7: `a file and a dangling foreign link with our name are conflicts`.
4. **A corrupt or hand-edited `.killer-skills.json`**: warn, then fall back to recognizing links into the repo and copies with a marker. Never delete anything based on a record that can't be read. Test in Task 7: `corrupt record falls back to recognition and removes nothing unrecognized`.
5. **The repo moved to another folder after installing**, so links point at the old path. Links listed in the record are re-pointed (`relink`), not reported as conflicts. Test in Task 7: `links recorded under an old repo path are relinked`.

---

## File Structure

| File | Responsibility |
|---|---|
| `tools/KillerSkills.Naming.psm1` | Frontmatter read and write (name, description, metadata), the label rule, and sibling-reference rewriting. Pure text and file functions. |
| `tools/KillerSkills.Install.psm1` | Skill discovery and checks, target resolution and detection, links, record file, sync plan and apply. |
| `install.ps1` | Command line: parameters, output, hook install, `-List`. Thin wrapper over the install module. |
| `pull.ps1` (modify) | Adds `label`/`flatten`, normalization via the naming module, a rename map in the lock, and a call to `install.ps1` at the end. |
| `targets.json` | Agent targets and their detection signs (committed). |
| `targets.local.json` | Per-machine overrides (git-ignored, optional). |
| `tests/Naming.Tests.ps1`, `tests/Pull.Tests.ps1`, `tests/Install.Tests.ps1`, `tests/Cli.Tests.ps1` | Pester 5 tests. |
| `tools/migrate-router-names.py` | One-off: rewrites `ui-ux-router` to the new names using the lock's rename maps. Deleted in the same task after use. |
| `bootstrap.ps1` | One-command setup: clone to, or pull, `~/.killer-skills`, run the install, offer the hook. |
| `docs/install.md`, `docs/maintaining.md`, `AGENTS.md`, `CLAUDE.md` | Docs for people and LLMs. |
| `tests/Bootstrap.Tests.ps1` | Bootstrap tests. |
| `.github/workflows/check.yml` | CI: `install.ps1 -Check`, Pester, and `check_index.py` on ubuntu-latest and windows-latest. |
| `sources.json`, `sources.lock.json`, `.gitignore`, `README.md` (modify) | Labels, renamed keys, ignore for `targets.local.json`, docs. |

---

### Task 0: Tooling in the dev container (not committed)

- [ ] **Step 1: Install PowerShell 7** from packages.microsoft.com (Ubuntu instructions: `packages-microsoft-prod.deb`, then `apt-get install -y powershell`). Run `pwsh -v` and expect `PowerShell 7.x`.
- [ ] **Step 2: Install Pester 5.** Try `pwsh -c "Install-Module Pester -MinimumVersion 5.5 -Force -Scope CurrentUser"`. If the PowerShell Gallery is blocked by the network proxy, download the `Pester` package from api.nuget.org (`https://api.nuget.org/v3-flatcontainer/pester/<ver>/pester.<ver>.nupkg`), unzip it into `~/.local/share/powershell/Modules/Pester/<ver>/`, and verify with `pwsh -c "Import-Module Pester; (Get-Module Pester).Version"`, expecting `5.x`.
- [ ] **Step 3: Check the existing script still parses:** `pwsh -NoProfile -c "[void][scriptblock]::Create((Get-Content -Raw ./pull.ps1)); 'ok'"`, expecting `ok`.

---

### Task 1: Naming module

**Files:**
- Create: `tools/KillerSkills.Naming.psm1`
- Test: `tests/Naming.Tests.ps1`

**Interfaces:**
- Produces:
  - `Get-SkillFrontmatter -Path <string> -> [hashtable] @{ Name=[string]|$null; Description=[string]|$null; Raw=[string] }`. It reads the first `---…---` block, allowing a leading BOM. `Description` supports plain, quoted, and block-scalar (`|`, `|-`, `>`, `>-`) values; block lines are joined with `\n` for `|` and with a space for `>`.
  - `Get-TopSkillFolders -Root <string> -> [string[]]` (absolute paths, sorted ordinally). A directory containing `SKILL.md` is a skill, and its subtree is not searched further. Directories whose name starts with `.` are skipped. `Root` itself counts as a skill only with `-IncludeRoot`.
  - `Get-LabeledName -Label <string> -UpstreamName <string> -> [string]`. Returns the upstream name unchanged if `$Label` equals one of its hyphen-separated words or the whole label appears as a contiguous run of its words (e.g. label `claude-bootstrap` in `claude-bootstrap-x`); otherwise returns `"$Label-$UpstreamName"`. An empty `$Label` returns the upstream name.
  - `Set-SkillName -Path <SKILL.md> -Name <string> -> void`. Replaces the `name:` line inside the frontmatter only, keeping the rest byte for byte.
  - `Set-SkillProvenance -Path <SKILL.md> -Source <string> -UpstreamName <string> -Commit <string> -> void`. If `metadata:` exists in the frontmatter, it removes any existing `ks-*` keys under it and inserts the four `ks-` keys directly after the `metadata:` line, using the block's indentation (default 2 spaces). Otherwise it appends a `metadata:` block just before the closing `---`.
  - `Update-SiblingReferences -Root <string> -Map <hashtable upstream->final> -> [int] filesChanged`. For every `*.md` under `$Root`, and for each map pair where upstream ≠ final, it replaces:
    - `../<up>/` and `../../<up>/` path segments, and `../<up>)` at the end of a link;
    - `/<up>` used as an invocation (preceded by start of line, whitespace, `(` or a backtick, and followed by a word boundary that isn't `-` or `/`);
    - `` `<up>` `` exact backticked names;
    - a frontmatter `parent: <up>` line.

    Matches are case-sensitive, and `<up>` is escaped with `[regex]::Escape`.

- [ ] **Step 1: Write the failing tests** in `tests/Naming.Tests.ps1`, in a `Describe 'Naming'` block that imports `tools/KillerSkills.Naming.psm1`:
  - `Get-TopSkillFolders`: on a fixture with `f/a/SKILL.md`, `f/a/sub/SKILL.md` and `.h/b/SKILL.md`, it returns only `f/a`. With `-IncludeRoot` on a root that holds `SKILL.md`, it returns the root alone.
  - `Get-LabeledName`:
    - `('superpowers','brainstorming')` gives `superpowers-brainstorming`;
    - `('superpowers','using-superpowers')` gives `using-superpowers`;
    - `('gsap','gsap-core')` gives `gsap-core`;
    - `('databricks','databricks-jobs')` gives `databricks-jobs`;
    - `('cloudflare','cf-cli')` gives `cloudflare-cf-cli`;
    - `('taste','gpt-taste')` gives `gpt-taste`;
    - `('taste','minimalist-ui')` gives `taste-minimalist-ui`;
    - `('emil','animate')` gives `emil-animate`;
    - `('claude-bootstrap','pwa-development')` gives `claude-bootstrap-pwa-development`;
    - `('','humanizer')` gives `humanizer`.
  - `Get-SkillFrontmatter`: a `description: |-` block of 3 lines returns them joined with `\n`; `name: "x"` returns `x`; a file without frontmatter returns `Name = $null`.
  - `Set-SkillName`: changes only the frontmatter `name:`. A body line `name: keep` after the frontmatter is unchanged.
  - `Set-SkillProvenance`:
    - with an existing `metadata:\n  version: "0.3.1"`, the result contains `  version: "0.3.1"` and `  ks-via: killer-skills`;
    - running it twice leaves exactly one `ks-commit:` line;
    - without `metadata:`, a block is added before the closing `---`.
  - `Update-SiblingReferences` with `@{ retro = 'mattpocock-retro'; 'grill-me' = 'mattpocock-grill-me' }`:
    - `` `../retro/SKILL.md` `` becomes `` `../mattpocock-retro/SKILL.md` ``;
    - `run /grill-me now` becomes `run /mattpocock-grill-me now`;
    - `` `grill-me` `` becomes `` `mattpocock-grill-me` ``;
    - `retrospective` and `/grill-me-later` are unchanged;
    - `../../retro/x.md` becomes `../../mattpocock-retro/x.md`.
- [ ] **Step 2: Run** `pwsh -NoProfile -c "Invoke-Pester tests/Naming.Tests.ps1 -Output Detailed"`. Expect a FAIL (the module isn't found).
- [ ] **Step 3: Implement** the six functions above in `tools/KillerSkills.Naming.psm1`, with `Export-ModuleMember` for each.
- [ ] **Step 4: Run** the same command. Expect all tests to PASS.
- [ ] **Step 5: Commit** `tools/KillerSkills.Naming.psm1 tests/Naming.Tests.ps1` with the message `naming: label rule, frontmatter edits, sibling reference rewrite`.

---

### Task 2: pull.ps1 applies labels

**Files:**
- Modify: `pull.ps1`
- Test: `tests/Pull.Tests.ps1`

**Interfaces:**
- Consumes: Task 1, all six functions.
- Produces, for later tasks:
  - `sources.json` entries take `"label": "<string>"` and `"flatten": true|false`. `prefix` is removed: if an entry still has it, `pull.ps1` throws `'<key>': "prefix" is replaced by "label" and "flatten"`. `flatten: true` is today's prefix behavior (move every `SKILL.md` folder up to the destination) without adding any prefix. `names: "frontmatter"` now chooses the upstream name used by the label rule.
  - Each lock entry gains `"names": { "<upstream>": "<final>" }`, covering every top-most skill in the entry.
  - Environment variable `KILLER_SKILLS_PULL_REPO_ROOT`. When it's set, `pull.ps1` uses it as `$root` instead of its own folder, so tests can run it against a fixture repo.
  - Switch `-NoInstall`. Without it, after a successful pull, `pull.ps1` runs `install.ps1` (Task 8) if that file exists.

Normalization, run after the existing layout step for each entry, in this order:
1. `Get-TopSkillFolders -Root <dest> -IncludeRoot`. If the destination itself holds `SKILL.md`, that one folder is the only skill.
2. For each skill: `upstream = (frontmatter name) or (folder name)` and `final = Get-LabeledName label upstream`.
3. **If the destination is the skill folder itself**, the leaf of the key must equal `final`. If not, throw `'<key>': this entry is a single skill named '<final>'; rename the key to '<parent>/<final>'`.
4. **Otherwise**, rename each skill folder to `final`. If the final name already exists, throw `duplicate folder name <final>`.
5. `Set-SkillName`, then `Update-SiblingReferences -Root <dest> -Map <all pairs of this entry>`, then `Set-SkillProvenance` with `Source = "<repo>#<subdir>"`.
6. Record `names` in the lock entry.

- [ ] **Step 1: Write the failing tests** in `tests/Pull.Tests.ps1`. Each test builds a fixture upstream git repo in `TestDrive:` (init, commit `skills/retro/SKILL.md` with `name: retro`, and `skills/ea/SKILL.md` with `name: ea` whose body has `` `../retro/SKILL.md` ``). It also builds a fixture "killer-skills" root with `sources.json`, then runs `pull.ps1 -NoInstall` with `KILLER_SKILLS_PULL_REPO_ROOT` set, using a `file://` URL. The tests:
  - `labels folders and names`: the entry `fam: {repo, subdir: skills, label: mattpocock}` gives `fam/mattpocock-retro/SKILL.md` with `name: mattpocock-retro`.
  - `rewrites sibling paths`: `fam/mattpocock-ea/SKILL.md` contains `../mattpocock-retro/SKILL.md`.
  - `stamps provenance`: it contains `ks-upstream-name: retro`, plus a `ks-commit:` equal to the fixture's HEAD.
  - `records names in lock`: `sources.lock.json` has `fam.names.retro = 'mattpocock-retro'`.
  - `no repeat`: with label `retro`, the folder stays `retro`.
  - `single-skill key must match`: entry `ui/ui-x` with `subdir: skills/retro` and label `mattpocock` throws a message containing `rename the key to 'ui/mattpocock-retro'`.
  - `prefix is refused`: an entry with `prefix` throws a message containing `replaced by "label"`.
  - `flatten`: upstream `skills/group/retro/SKILL.md` with `flatten: true` and label `m` gives `fam/m-retro/`.
  - `idempotent`: pulling twice gives the same tree, with one `ks-commit:` line.
- [ ] **Step 2: Run** `pwsh -NoProfile -c "Invoke-Pester tests/Pull.Tests.ps1 -Output Detailed"`. Expect FAIL.
- [ ] **Step 3: Implement** the changes in `pull.ps1`: read `label` and `flatten` in `Get-PullPlan`, add the root override and `-NoInstall`, replace the `prefix` branch with the `flatten` branch, add a `Normalize-Entry` function that runs the order above, and return `names` from `Sync-Source` into the lock. Update the header comment's field list.
- [ ] **Step 4: Run** the same command. Expect PASS. Then run `pwsh ./pull.ps1 -NoInstall nosuchentry` and expect the existing `unknown: nosuchentry` error, which confirms argument handling still works.
- [ ] **Step 5: Commit** `pull.ps1 tests/Pull.Tests.ps1` with the message `pull: label skills by source, fix sibling refs, stamp provenance`.

---

### Task 3: Migrate the repo to the new names

**Files:**
- Modify: `sources.json`, `sources.lock.json`, every pulled folder (regenerated by the pull), 4 local `SKILL.md` files, `README.md` (the `prefix`/`names` rows of the field table).

- [ ] **Step 1: Set labels in `sources.json`** using exactly these values. Each entry that had `prefix` gets `flatten: true` and loses `prefix`.
  - `superpowers: superpowers`
  - `databricks: databricks`
  - `mattpocock: mattpocock` (flatten)
  - `azure: azure`
  - `anthropic: anthropic`
  - `langgraph: langchain`
  - `mlflow: mlflow` (flatten)
  - `brag: brag`
  - `archify: archify`
  - `ui-ux/ui-ux-motion-gsap: gsap` (flatten)
  - `ui-ux/ui-ux-motion-emilkowalski: emil` (flatten)
  - `graphify: graphify`
  - `cloudflare: cloudflare`
  - `ui-ux/ui-ux-taste-classics: taste` (flatten, names frontmatter)
  - `ui-ux/ui-ux-taste-imagegen: taste` (flatten, names frontmatter)

  Single-skill entries are renamed to their final key:

  | Old key | New key | Label |
  |---|---|---|
  | `ui-ux/ui-ux-web-design-guidelines` | `ui-ux/vercel-web-design-guidelines` | `vercel` |
  | `ui-ux/ui-ux-responsive-design` | `ui-ux/wshobson-responsive-design` | `wshobson` |
  | `ui-ux/ui-ux-design-responsive` | `ui-ux/shreyas-design-responsive` | `shreyas` |
  | `ui-ux/ui-ux-pwa-development` | `ui-ux/claude-bootstrap-pwa-development` | `claude-bootstrap` |
  | `ui-ux/ui-ux-mobile-responsiveness` | `ui-ux/hoodini-mobile-responsiveness` | `hoodini` |
  | `ui-ux/ui-ux-swiftui-expert-skill` | `ui-ux/swiftui-expert-skill` | `swiftui` |
  | `ui-ux/ui-ux-shadcn` | `ui-ux/shadcn` | `shadcn` |
  | `ui-ux/ui-ux-hallmark` | `ui-ux/hallmark` | `hallmark` |
  | `ui-ux/ui-ux-taste-design-taste-frontend` | `ui-ux/design-taste-frontend` | `taste` |

- [ ] **Step 2: Remove the old folders** of renamed keys with `git rm -r -q` (`ui-ux/ui-ux-web-design-guidelines` and so on), and rename their keys in `sources.lock.json`.
- [ ] **Step 3: Run** `pwsh ./pull.ps1 -NoInstall`. Expect every entry to print a line and no `FAILED`. (The UI-UX router check will warn at this point. Task 9 fixes it.)
- [ ] **Step 4: Fix the local `name:` mismatches** so that `name:` equals the folder: `pptx-clean-slides`, `prompting-canon-skill`, `llm-tool-calling-skill`, `databricks-custom-agents-deploy`.
- [ ] **Step 5: Verify** with this one-liner. Expect `collisions=0 mismatches=0` and a maximum length of 64 or less.
  ```
  python3 -c "import os,re;c={};m=0;L=0
  for d,ds,fs in os.walk('.'):
      ds[:]=[x for x in ds if not x.startswith('.')]
      if 'SKILL.md' in fs and d!='.':
          ds[:]=[];n=re.search(r'^name:\s*[\"\']?([^\"\'\n]+?)[\"\']?\s*$',open(d+'/SKILL.md',encoding='utf-8').read(),re.M).group(1);b=os.path.basename(d);c[b]=c.get(b,0)+1;m+=n!=b;L=max(L,len(b))
  print('collisions=%d mismatches=%d max=%d'%(sum(v>1 for v in c.values()),m,L))"
  ```
  Then run `git diff --stat | tail -1` to review the scale of the change. Note in the commit message that upstream content also moved forward to the latest commits.
- [ ] **Step 6: Commit** everything with the message `migrate: name pulled skills <label>-<skill>`.

---

### Task 4: Discover and check skills

**Files:**
- Create: `tools/KillerSkills.Install.psm1` (this task adds the discovery functions)
- Test: `tests/Install.Tests.ps1`

**Interfaces:**
- Consumes: `Get-SkillFrontmatter` (Task 1). The install module imports the naming module from `$PSScriptRoot`.
- Produces:
  - `Get-RepoSkills -Root <string> -> [pscustomobject[]]`, one object per skill, sorted by Name: `@{ Name; Path (absolute); RelPath ('/'-separated); Description; UpstreamName ($null for local); Problems [string[]] }`. It walks with `Get-TopSkillFolders -Root` (Task 1, without `-IncludeRoot`).
  - `Test-RepoSkills -Skills <obj[]> -> [pscustomobject] @{ Fatal [string[]]; Skipped [obj[]]; Valid [obj[]] }`.
    - **Fatal:** two or more skills with the same Name gives `duplicate name '<n>': <relpath1>, <relpath2>`.
    - **Per skill** (which adds to `Problems` and moves the skill to `Skipped`):
      - `name '<n>' does not match folder '<f>'`
      - `name '<n>' must be lowercase letters, digits and single hyphens`
      - `name longer than 64`
      - `missing description`
      - `description is <len> characters, over 1024`
- [ ] **Step 1: Write the failing tests**, `Describe 'Discovery'`. The fixture root (with a space in the path) holds `fam/a-one/SKILL.md`, `fam/a-one/sub/SKILL.md` (nested), `b-two/SKILL.md`, `.hidden/c/SKILL.md` and `docs/readme.md`. The tests:
  - `finds top-most skills only`: Names equal `a-one, b-two`.
  - `RelPath uses forward slashes`: `fam/a-one`.
  - `duplicate names are fatal`: add `other/a-one/SKILL.md`, and `Fatal[0]` matches `duplicate name 'a-one'`.
  - `long description skips one skill`: a 1025-character description puts that skill in Skipped with a problem matching `over 1024`, and the other skill stays in Valid.
  - `name mismatch skips`.
  - `uppercase name skips`.
- [ ] **Step 2: Run** `pwsh -NoProfile -c "Invoke-Pester tests/Install.Tests.ps1 -Output Detailed"`. Expect FAIL.
- [ ] **Step 3: Implement** `Get-RepoSkills` and `Test-RepoSkills`. `UpstreamName` comes from frontmatter `metadata.ks-upstream-name` when present.
- [ ] **Step 4: Run** the tests. Expect PASS. Then run `pwsh -NoProfile -c "Import-Module ./tools/KillerSkills.Install.psm1; (Test-RepoSkills (Get-RepoSkills .)).Skipped.Name"` on the real repo, and expect exactly `claude-api` (after Task 3).
- [ ] **Step 5: Commit** with the message `install: discover and check skills`.

---

### Task 5: Targets and detection

**Files:**
- Create: `targets.json`
- Modify: `tools/KillerSkills.Install.psm1`, `.gitignore` (add `targets.local.json`)
- Test: `tests/Install.Tests.ps1`

**Interfaces:**
- Produces: `Resolve-Targets -ConfigPath <string> [-LocalPath <string>] [-HomeDir <string>] [-Only <string>] -> [pscustomobject[]]`. Each object is `@{ Name; Path (absolute, ~ expanded with HomeDir, default [Environment]::GetFolderPath('UserProfile')); Mode 'link'|'copy'; State 'auto'|'on'|'off'; Detected [bool]; DetectedBy [string]|$null; Active [bool]; Skip [string[]] }`.
  - `Active` is `State -eq 'on'`, or `State -eq 'auto' -and Detected`. `-Only` makes just that target active, regardless of state, and throws `unknown target '<x>'. Known: claude, agents` for an unknown name.
  - The three kinds of sign: `{"dir": p}` is `Test-Path -PathType Container`; `{"command": n}` is `Get-Command -ErrorAction SilentlyContinue`; `{"glob": p}` is a `Get-ChildItem` on the parent of the expanded pattern, filtered with `-Filter <leaf>` and requiring at least one match. `DetectedBy` is `"<kind> <value as written>"` for the first sign that's true.
  - `targets.local.json` has the shape `{ "targets": { "<name>": { "state": "on"|"off"|"auto", "path": "...", "mode": "..." } }, "skip": {…} }`. Its fields override `targets.json` per key, and its `skip` lists are concatenated.
- `targets.json` content, exact:
  ```json
  {
    "targets": {
      "claude": { "path": "~/.claude/skills", "mode": "link",
                  "detect": [ {"dir": "~/.claude"}, {"command": "claude"} ] },
      "agents": { "path": "~/.agents/skills", "mode": "link",
                  "detect": [ {"dir": "~/.codex"}, {"command": "codex"},
                              {"glob": "~/.vscode/extensions/github.copilot-chat-*"},
                              {"glob": "~/.vscode-insiders/extensions/github.copilot-chat-*"} ],
                  "note": "read by Codex and VS Code Copilot" }
    },
    "skip": { "claude": [], "agents": [] },
    "checkIgnore": ["claude-api"]
  }
  ```
  `Resolve-Targets` ignores `checkIgnore`. It is read by `install.ps1 -Check` (Task 8). This is a plan decision: without it, CI would stay red over an upstream description we don't edit.
- [ ] **Step 1: Write the failing tests**, `Describe 'Targets'`, with a fixture home in `TestDrive:`:
  - `nothing detected`: both targets have `Active = $false`.
  - `dir sign`: create `~/.claude`, and claude has `Active` with `DetectedBy = 'dir ~/.claude'`.
  - `glob sign`: create `~/.vscode/extensions/github.copilot-chat-0.30.0`, and agents is `Active`.
  - `local off wins`: with `~/.claude` present and local `{"targets":{"claude":{"state":"off"}}}`, claude is not Active.
  - `local on without detection`: agents is Active.
  - `-Only agents`: only agents is Active.
  - `unknown -Only throws`.
  - `skip lists merge`: base `["a"]` plus local `["b"]` gives `a,b`.
  - `~ expands into HomeDir with a space`.
- [ ] **Step 2: Run** the tests. Expect FAIL.
- [ ] **Step 3: Implement** `Resolve-Targets`, write `targets.json`, and add the `.gitignore` line.
- [ ] **Step 4: Run** the tests. Expect PASS.
- [ ] **Step 5: Commit** with the message `install: targets with auto-detection`.

---

### Task 6: Safe links

**Files:**
- Modify: `tools/KillerSkills.Install.psm1`
- Test: `tests/Install.Tests.ps1`

**Interfaces:**
- Produces:
  - `New-SkillLink -Path <link path> -Target <dir> -> void`. On Windows, a directory junction (`cmd /c mklink /J "<path>" "<target>"`, or `New-Item -ItemType Junction`). Elsewhere, `New-Item -ItemType SymbolicLink`. It throws if `Path` already exists.
  - `Get-SkillLinkTarget -Path <string> -> [string]|$null`. Returns the absolute target if `Path` is a junction or symlink (`(Get-Item -Force).LinkType` with `.Target`), and `$null` if it's a real directory, a file, or doesn't exist. It works on a dangling link.
  - `Remove-SkillLink -Path <string> -> void`. Removes **only the link**. On Windows that's `[IO.Directory]::Delete($Path, $false)`; elsewhere, `[IO.File]::Delete($Path)` for a symlink. It throws `not a link: <path>` when `Get-SkillLinkTarget` returns `$null`.
- [ ] **Step 1: Write the failing tests**, `Describe 'Links'`:
  - `link resolves`: create `repo dir/s/SKILL.md`, link `agent dir/s` to it, and `Get-Content agent dir/s/SKILL.md` gives the file.
  - `remove keeps the source`: after `Remove-SkillLink`, the link is gone and `repo dir/s/SKILL.md` still exists.
  - `remove refuses a real folder`.
  - `dangling link`: delete the source; `Get-SkillLinkTarget` still returns the old path; `Remove-SkillLink` succeeds.
  - `relative sibling path resolves through a link`: `repo/fam/a/ref.md` reads `../b/x.md`; link both `a` and `b` into the agent dir; `Get-Content (Join-Path 'agent/a' '../b/x.md')` succeeds.
- [ ] **Step 2: Run.** Expect FAIL.
- [ ] **Step 3: Implement** the three functions.
- [ ] **Step 4: Run.** Expect PASS on Linux here; Windows coverage comes from CI (Task 10).
- [ ] **Step 5: Commit** with the message `install: create and remove links without touching their source`.

---

### Task 7: Sync plan and apply

**Files:**
- Modify: `tools/KillerSkills.Install.psm1`
- Test: `tests/Install.Tests.ps1`

**Interfaces:**
- Consumes: `Get-RepoSkills`/`Test-RepoSkills` (Task 4), the target objects (Task 5), and the link functions (Task 6).
- Produces:
  - `Read-InstallRecord -TargetPath <string> -> [pscustomobject] @{ Ok [bool]; Repo [string]|$null; Skills [hashtable name->@{mode;source;hash}]; Warning [string]|$null }`. A missing file gives `Ok = $true` with empty Skills. Invalid JSON gives `Ok = $false` and `Warning = "record unreadable: <msg>"`.
  - `Write-InstallRecord -TargetPath -Repo -Skills -> void`. Writes `{ "version": 1, "repo": "<abs>", "skills": { … } }`, with keys sorted.
  - `Get-SkillHash -Path <dir> -> [string]`. SHA256 over each file's `/`-separated relative path plus a NUL byte plus its bytes, in ordinal path order, excluding `.killer-skills`. Returns lowercase hex.
  - `Get-SyncPlan -Target <obj> -Skills <Valid obj[]> -RepoRoot <string> [-Adopt] [-Uninstall] -> [pscustomobject[]]`. Each action is `@{ Kind; Name; Target (target name); Path (in target); Source (in repo)|$null; Reason }`, where Kind is one of `add`, `update`, `relink`, `remove`, `backup-remove`, `adopt`, `conflict`, `keep`, `note`.

    *Owned* means: in a record that could be read; or, if the record can't be read, a link whose target is under `RepoRoot` (or under the recorded `Repo`), or a directory containing a `.killer-skills` marker. *Desired* means the valid skills minus `Target.Skip`, or nothing at all with `-Uninstall`.

    The plan, per name:
    - desired, not owned, path free: `add`
    - desired, not owned, path exists:
      - with `-Adopt`: `adopt`
      - otherwise: `conflict`, with Reason `exists, not installed by killer-skills`
    - owned, desired, link mode:
      - link target equals the source: `keep`
      - otherwise: `relink`
    - owned, desired, copy mode:
      - installed hash equals the recorded hash, and the recorded hash differs from the repo hash: `update`
      - installed hash differs from the recorded hash: `backup-remove`, then `add` (Reason `edited by hand`)
      - otherwise: `keep`
    - owned, not desired:
      - copy whose hash differs from the recorded hash: `backup-remove`
      - otherwise: `remove`
    - also: a record that can't be read gives one `note` with its Warning; a recorded mode that differs from `Target.Mode` gives `remove` then `add`.
  - `Invoke-SyncPlan -Plan <obj[]> -Target <obj> -RepoRoot <string> [-WhatIf] -> [pscustomobject] @{ Added; Updated; Removed; Conflicts; BackedUp [int] }`.
    - It creates the target folder if it's missing.
    - It applies the actions in this order: `backup-remove`, `remove`, `relink`, `update`, `adopt`, `add`.
    - Link mode uses `New-SkillLink`. Copy mode uses `Copy-Item -Recurse`, then writes the `.killer-skills` marker containing the source RelPath.
    - Backups go to the backup folder from Global Constraints, using `Move-Item`. For a link, the link is removed and nothing is backed up.
    - It writes the record after **each** action.
    - With `-WhatIf` it changes nothing and returns the counts it would have produced.
  - `Find-MissingSiblings -Skills <Valid obj[]> -Target <obj> -> [string[]]`. Scans each installed skill's `*.md` files for `../<n>/` and `../../<n>/` where `<n>` is the name of a skill in the repo (valid or skipped) that won't be installed in this target (skipped by check, or in `Target.Skip`). Returns `"<target>: <skill> references '<n>', which is not installed there"`. The default run prints these as warnings after each target.
  - `Find-PluginOverlap -Skills <obj[]> -PluginsDir <string> -> [string[]]`. Lists upstream names of our skills that match a `name:` of any `SKILL.md` under `PluginsDir` (default `~/.claude/plugins`), as `"<ours> (plugin skill '<upstream>')"`.
- [ ] **Step 1: Write the failing tests**, `Describe 'Sync'`, using a fixture repo with skills `fam/x-a`, `fam/x-b` and `y-c`, plus a target dir. Each test calls `Get-SyncPlan`, then `Invoke-SyncPlan`:
  - `first install adds all`: 3 links and a record with 3 entries.
  - `second run keeps all`: every action is `keep`, and the counts are all 0.
  - `removed upstream`: delete `fam/x-b` from the repo; the plan has `remove x-b`; afterwards the link is gone and the other two remain.
  - `renamed upstream`: rename `y-c` to `y-d` (folder and name); the plan is `remove y-c` and `add y-d`.
  - `foreign same-name folder is a conflict`: a pre-existing real dir `x-a` gives `conflict`, and its content is unchanged.
  - `-Adopt backs up then links`: the backup folder contains `x-a/`, and `x-a` is now a link.
  - `foreign folders are never touched`: `mine/` exists before and after, unchanged, and isn't in the record.
  - `copy mode edited by hand is backed up`: Mode `copy`, install, edit the installed `x-a/SKILL.md`, then delete the source skill; the plan has `backup-remove x-a` and the backup holds the edited file.
  - `copy mode refreshes on change`: edit the repo's `x-a/SKILL.md`; the plan has `update x-a`; afterwards the installed copy matches.
  - `skip removes from target`: `Skip = @('y-c')` gives `remove y-c`.
  - `-Uninstall removes only ours`.
  - `-WhatIf changes nothing`: the target listing and record bytes are identical before and after.
  - `Invoke-SyncPlan creates a missing target folder` (Review Focus 2).
  - `a file and a dangling foreign link with our name are conflicts` (Review Focus 3).
  - `corrupt record falls back to recognition and removes nothing unrecognized` (Review Focus 4): write `{` to the record; a link into the repo for a skill no longer desired is removed; a foreign real dir stays.
  - `links recorded under an old repo path are relinked` (Review Focus 5): install from `repo A`, move the repo to `repo B`, and plan from `repo B`; all three are `relink`, and afterwards they resolve.
  - `missing sibling warning`: `fam/x-a/SKILL.md` contains `../x-b/x.md` and `Skip = @('x-b')`; the result has one entry containing `references 'x-b'`.
  - `plugin overlap`: a fixture plugins dir with `skills/brainstorming/SKILL.md` (`name: brainstorming`), and our skill with `UpstreamName = 'brainstorming'`, gives one string containing `superpowers-brainstorming`.
- [ ] **Step 2: Run.** Expect FAIL.
- [ ] **Step 3: Implement** the functions listed above.
- [ ] **Step 4: Run** all `tests/Install.Tests.ps1`. Expect PASS.
- [ ] **Step 5: Commit** with the message `install: reconcile target folders against a record`.

---

### Task 8: install.ps1 command line, hook, and pull integration

**Files:**
- Create: `install.ps1`
- Modify: `pull.ps1` (the end-of-run call is already designed in Task 2; check it here end to end)
- Test: `tests/Cli.Tests.ps1`

**Interfaces:**
- Consumes: every function in Tasks 4–7.
- Produces: the command line.
  ```
  install.ps1 [-Target <name>] [-WhatIf] [-Adopt] [-Uninstall] [-Check] [-List] [-InstallHook] [-FromHook]
              [-HomeDir <path>] [-RepoRoot <path>]
  ```
  `-HomeDir` and `-RepoRoot` exist only for tests, with defaults of the user profile and `$PSScriptRoot`.

  Behavior:
  - **`-Check`:** prints every Fatal and Skipped problem, then `checked <n> skills: <v> valid, <s> skipped`. A skipped skill whose name is in `checkIgnore` is printed with the suffix ` (ignored)`. Exits 1 if there are any Fatal problems **or any Skipped skill not in `checkIgnore`** (the CI gate). Touches no target. It also prints the per-target sibling warnings from `Find-MissingSiblings`.
  - **Default run:** check, then exit 1 on any Fatal. Warn about each Skipped skill (`skipped <name>: <problem>`). Then, for each target:
    - **Active:** plan and apply, then print exactly `<name padded to 8> <path>  +<added> added  ~<updated> updated  -<removed> removed  !<conflicts> conflicts`, then one line per non-`keep` action (`  + name`, `  - name`, `  ~ name`, `  ! name: <reason>`).
    - **Inactive, with a readable record holding skills:** `<name> not detected, <k> skills left in <path>; run -Uninstall -Target <name> to remove them`.
    - **Inactive, with no record:** `<name> not detected, skipped`.

    After the targets, print each `Find-PluginOverlap` result as `note: <entry> also comes from a Claude Code plugin; add it to skip.claude to avoid loading it twice`.
  - **`-WhatIf`:** the same output, prefixed with `would:`. Changes nothing.
  - **`-Json`:** prints only one JSON document to stdout: `{ "ok": bool, "skipped": [{"name","problems"}], "targets": [{"name","path","active","detectedBy","added","updated","removed","conflicts","actions":[{"kind","name","reason"}]}], "notes": [string] }`. It works with `-WhatIf` and `-Check`, and exit codes are unchanged.
  - **`-List`:** a table with the columns `Name`, `Source` (`ks-source`, or `local`), `Commit` (7 characters), and `Installed in` (comma-separated target names whose record contains the name).
  - **`-InstallHook`:** writes `.git/hooks/post-merge`, LF line endings, executable on non-Windows (`chmod +x`):
    ```sh
    #!/bin/sh
    # killer-skills: sync agent skills after a pull
    if command -v pwsh >/dev/null 2>&1; then PS=pwsh; else PS=powershell; fi
    "$PS" -NoProfile -ExecutionPolicy Bypass -File "$(git rev-parse --show-toplevel)/install.ps1" -FromHook
    exit 0
    ```
    It refuses to overwrite an existing hook that doesn't contain the `# killer-skills` line, printing `post-merge hook exists and is not ours: <path>`.
  - **`-FromHook`:** if the current branch is not the default branch, prints `killer-skills: on '<branch>', not '<default>'; skills not synced` and exits 0. Otherwise it runs normally; any exception becomes a warning, and it exits 0.
  - **A manual run off the default branch:** prints `warning: on '<branch>', not '<default>'; installing this branch's skills` and continues.
- [ ] **Step 1: Write the failing tests** in `tests/Cli.Tests.ps1`. Each one runs `pwsh -NoProfile -File install.ps1` as a child process with `-HomeDir`/`-RepoRoot` pointing at fixtures (a fixture repo initialized as git on `main`):
  - `-Check exit codes`: exits 0 on a clean fixture, and exits 1 with a 1025-character description, with output containing `over 1024`.
  - `-Check ignores listed names`: the same fixture, with that skill's name in `checkIgnore`, exits 0 and prints `(ignored)`.
  - `default run output`: with `~/.claude` present, the output matches `^claude +.*\+3 added`, and agents prints `agents not detected, skipped`.
  - `-WhatIf creates nothing`.
  - `-Json parses`: `ConvertFrom-Json` on the output gives `targets[0].added -eq 3` for claude.
  - `-List shows targets`: after the install, the `y-c` row contains `claude`.
  - `-InstallHook writes an executable hook containing '# killer-skills'`, and a second run is idempotent.
  - `-InstallHook refuses a foreign hook`.
  - `-FromHook on a feature branch syncs nothing and exits 0`.
  - `-Uninstall -Target claude` leaves the claude dir with only foreign folders.
- [ ] **Step 2: Run.** Expect FAIL.
- [ ] **Step 3: Implement** `install.ps1`.
- [ ] **Step 4: Run** all tests: `pwsh -NoProfile -c "Invoke-Pester tests -Output Detailed"`. Expect PASS.
- [ ] **Step 5: Real-repo smoke test**, against a throwaway home: `pwsh ./install.ps1 -HomeDir "$TMPDIR/home x" -Target claude`. Expect `+253 added` (254 skills minus `claude-api`; the exact count is whatever Task 3 produced, minus skipped). Then run `ls "$TMPDIR/home x/.claude/skills/superpowers-brainstorming/SKILL.md"`, which must exist.
- [ ] **Step 6: Commit** with the message `install: command line, git hook, list`.

---

### Task 9: ui-ux-router to the new names

**Files:**
- Create, then delete in the same task: `tools/migrate-router-names.py`
- Modify: `ui-ux-router/SKILL.md`, `ui-ux-router/references/skill-index.md`, `ui-ux-router/references/conflicts.md`, `ui-ux-router/references/improve-sweep.md`

**Interfaces:**
- Consumes: `names` maps in `sources.lock.json` (Task 2), and the old folder names, from `git show HEAD~N:sources.lock.json` or from `git log`. Build two maps:
  - old name to new, from each ui-ux lock entry's `names`;
  - old folder to new, where the old folder is `ui-ux-…` as it was before Task 3. Get it with `git ls-tree -r --name-only <commit before Task 3> ui-ux | grep SKILL.md`, joined to the new name through the `ks-upstream-name`/`name` pair.

- [ ] **Step 1: Write `tools/migrate-router-names.py`.** It replaces backticked exact tokens only (`` `old` `` becomes `` `new` ``) in the four router files, first for folders, then for names. It also rewrites the family-folder sentence in `skill-index.md` line 5, so that the fallbacks read `~/.claude/skills/<name>/` and `~/.agents/skills/<name>/`, and drops the `~/.cursor` fallback.
- [ ] **Step 2: Run it**, then `python3 ui-ux-router/scripts/check_index.py`. Expect exit 0 and no errors. Warnings about backticked names that aren't skills must be resolved by hand until there are none.
- [ ] **Step 3: Read the router's `SKILL.md` diff** and check that every name in it exists (`grep -o '`[a-z0-9-]*`'` cross-checked against the folder list). Delete `tools/migrate-router-names.py`.
- [ ] **Step 4: Commit** the router files with the message `ui-ux-router: route by the new skill names`.

---

### Task 10: bootstrap.ps1

**Files:**
- Create: `bootstrap.ps1`
- Test: `tests/Bootstrap.Tests.ps1`

**Interfaces:**
- Consumes: `install.ps1` (Task 8), and its `-InstallHook` and `-HomeDir`.
- Produces: `bootstrap.ps1 [-Repo <url>] [-Dir <path>] [-Hook] [-NoHook] [-WhatIf] [-HomeDir <path>]`.
  - Defaults: `-Repo https://github.com/404MiguelMarinhoNotFound/killer-skills.git`, `-Dir <HomeDir>/.killer-skills`, `-HomeDir` the user profile. `-HomeDir` is passed through to `install.ps1`.
  - It must work when piped through `iex`, so it uses no `$PSScriptRoot`.
  - Steps:
    1. If there's no `git`, throw `git is not installed; install it and run this again`.
    2. If `Dir` is missing, `git clone --quiet <Repo> <Dir>`.
    3. If it exists, has a `.git`, and `git -C Dir remote get-url origin` matches `Repo` (compared with `.git`, case and trailing `/` ignored), run `git -C Dir pull --ff-only --quiet`. If the pull fails, throw `could not update <Dir>: <git output>; resolve it there and run this again`.
    4. If it exists otherwise, throw `<Dir> exists and is not a clone of <Repo>; move it or pass -Dir`.
    5. Run `& <pwsh-or-powershell> -NoProfile -File <Dir>/install.ps1 [-WhatIf] -HomeDir …` and pass its exit code through.
    6. Hook: `-Hook` runs `install.ps1 -InstallHook`; `-NoHook` does nothing. Otherwise, if interactive (`[Environment]::UserInteractive` and `-not [Console]::IsInputRedirected`), ask `Sync skills automatically after every git pull? [Y/n]`. If not interactive, print `to sync after every git pull, run: pwsh <Dir>/install.ps1 -InstallHook`.
    7. Last line: `killer-skills ready: <Dir> at <short commit>`.
- [ ] **Step 1: Write the failing tests**, using a fixture bare repo in `TestDrive:` (with a space in the path) that holds a minimal `install.ps1` stub, which writes a marker file and its args:
  - `fresh clone` creates Dir and runs install.
  - `re-run pulls`: push a new commit to the fixture, re-run, and the clone's HEAD equals the new commit.
  - `foreign dir refused`.
  - `different origin refused`.
  - `non-interactive never prompts`: run with stdin redirected and without `-Hook`/`-NoHook`; it finishes and prints the `-InstallHook` hint.
  - `-Hook installs the hook`: the stub receives `-InstallHook`.
  - `works via scriptblock`: `& ([scriptblock]::Create((Get-Content -Raw bootstrap.ps1))) -Repo <fixture> -Dir <d> -NoHook` succeeds.
- [ ] **Step 2: Run** `pwsh -NoProfile -c "Invoke-Pester tests/Bootstrap.Tests.ps1 -Output Detailed"`. Expect FAIL.
- [ ] **Step 3: Implement** `bootstrap.ps1`.
- [ ] **Step 4: Run.** Expect PASS.
- [ ] **Step 5: Commit** with the message `bootstrap: one-command setup and update`.

---

### Task 11: CI and docs

**Files:**
- Create: `.github/workflows/check.yml`, `docs/install.md`, `docs/maintaining.md`, `AGENTS.md`, `CLAUDE.md`
- Modify: `README.md`

- [ ] **Step 1: Write `check.yml`.** It runs on push and pull_request, with a matrix of `ubuntu-latest` and `windows-latest`. Steps: checkout; on windows `Install-Module Pester -MinimumVersion 5.5 -Force -SkipPublisherCheck`; `pwsh -NoProfile -File install.ps1 -Check`; `pwsh -NoProfile -c "Invoke-Pester tests -CI"`; `python ui-ux-router/scripts/check_index.py`. Add one windows-only step, `powershell -NoProfile -c "Invoke-Pester tests/Install.Tests.ps1 -CI"`, so Windows PowerShell 5.1 is covered.
- [ ] **Step 2: Write `docs/install.md`**, for people and LLMs. Every instruction is a literal command, with no "e.g." and no placeholders except `<your-fork-url>`. Sections:
  1. **Quick start**: the one-liner for Windows (`irm … | iex`) and for macOS/Linux (`pwsh -c "irm … | iex"`), then a sample of the successful output.
  2. **What it changes**: `~/.killer-skills`, `~/.claude/skills`, `~/.agents/skills`, the record file and the hook. Nothing else is touched.
  3. **Verify**: `pwsh ~/.killer-skills/install.ps1 -List`, and `-Json` with the fields to check (`ok`, `targets[].active`, `conflicts`).
  4. **Update**: re-run the one-liner, or `git -C ~/.killer-skills pull` with the hook installed.
  5. **Remove**: `install.ps1 -Uninstall`, then delete `~/.killer-skills`.
  6. **Options**: every `install.ps1` and `bootstrap.ps1` parameter in a table, `targets.local.json` with an example, and what detection checks.
  7. **Exit codes**: 0 success; 1 for a check failure or error. The hook always exits 0.
  8. **Troubleshooting**, as a table of symptom, cause and command:
     - `conflicts` (`-Adopt`);
     - an agent not detected (`targets.local.json` with `state: on`);
     - skills not showing in Codex or Copilot (`mode: copy`);
     - a pull that didn't sync (`-InstallHook`, or the branch isn't `main`);
     - `could not update` (resolve it in `~/.killer-skills`);
     - a skill duplicated by a plugin (`skip`).
- [ ] **Step 3: Write `docs/maintaining.md`.** Move the README's "Maintaining this repo" section here unchanged, then update the field table: add `label` and `flatten`, remove `prefix`, reword `names`, and add the naming rule with its examples table from the spec.
- [ ] **Step 4: Write `AGENTS.md`** (under 40 lines):
  - what the repo is;
  - layout: families are folders, each skill is a folder named `<label>-<skill>`, and local skills have bare names;
  - **rules**:
    - to install, update or remove these skills on a machine, follow `docs/install.md`;
    - never hand-edit a pulled folder; change `sources.json` and run `pwsh ./pull.ps1 <key>`;
    - local skills are listed under `local` in `sources.json`;
    - run `pwsh ./install.ps1 -Check` and `Invoke-Pester tests` before committing;
    - UI-UX changes need `python ui-ux-router/scripts/check_index.py` to pass.

  Write `CLAUDE.md` as the single line `@AGENTS.md`.
- [ ] **Step 5: Rewrite `README.md`** as: title and one-paragraph intro; **Quick start** (the one-liner, linking to `docs/install.md`); **Update / Remove** (2 lines each); **What's inside** (the current families table, with names updated); **Naming** (one paragraph with 3 examples); **Maintaining** (2 lines, linking to `docs/maintaining.md`).
- [ ] **Step 6: Verify:** `pwsh -NoProfile -c "Invoke-Pester tests -CI"` and `pwsh ./install.ps1 -Check` both exit 0, and `grep -c "irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1" README.md docs/install.md` is at least 1 in each.
- [ ] **Step 7: Commit and push** with the message `ci and docs: quick start, install guide, AGENTS.md`, using `git push -u origin claude/elegant-franklin-k62t1p`.

---

## Left for the user, on the real machine (not tasks here)

- On Windows, run the Quick start one-liner from the README (or `pwsh ./install.ps1 -WhatIf`, then `pwsh ./install.ps1`), and confirm Claude Code, Codex and Copilot each show `superpowers-brainstorming`. If Codex or Copilot doesn't discover junctions, set `"mode": "copy"` for `agents` in `targets.local.json` and re-run.
- `pwsh ./install.ps1 -InstallHook` to opt in to syncing on `git pull`.
