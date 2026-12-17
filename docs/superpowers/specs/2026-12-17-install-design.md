# Installing killer-skills into agent skills folders

Date: 2026-12-17
Status: design, awaiting approval (naming decided)

## Intent

The repo is the one place all my agent skills live, grouped by family (`superpowers/`, `azure/`, `ui-ux/`…). Agents can't use that layout: each one reads a single flat folder of `<name>/SKILL.md`. The goal is to make the repo stay organized and still have **every skill installed globally** in every agent I use, kept in sync with the repo automatically: added, updated and removed, without touching anything in those folders that isn't ours.

Agents in scope now: **VS Code (GitHub Copilot)**, **Claude Code** (CLI and its VS Code extension), **Codex**. Adding another agent later must be a data change, not a code change.

## Goals

- One command installs or syncs every skill into every enabled agent's global folder.
- Each run reconciles: it adds new skills, updates changed ones, and removes skills that left the repo (for example an upstream family dropping 18 skills), in every agent folder.
- It never modifies or deletes a folder it didn't install: your own skills, other tools' skills, same-named folders.
- `git pull` (and `pull.ps1`) sync automatically. Nobody has to remember to run the installer.
- A dry run shows the exact plan before anything changes.
- Agent-agnostic: agents are described in a data file.

## Non-goals

- Choosing a subset of skills. Everything in the repo goes global (decided).
- Per-project installs (`.claude/skills` in a repo). Possible later through the same targets file, but not built now.
- Changing what any skill says, beyond the naming fixes below.

## Anti-goals (a failure even if it "works")

- Deleting or overwriting a skill the user or another tool put in an agent folder.
- Deleting real files in the repo while removing a link (the Windows junction trap).
- An agent showing the same skill two or three times.
- Breaking skills that reference each other by relative path (`../using-superpowers/references/…`).

## Constraints, from the repo and the agents' docs

- **Agent folders** (personal scope):
  - Claude Code: `~/.claude/skills/` (CLI and VS Code extension).
  - VS Code Copilot: `~/.copilot/skills/` per the VS Code docs. Microsoft's Visual Studio docs say Copilot also reads `~/.claude/skills/` and `~/.agents/skills/`. `chat.agentSkillsLocations` is deprecated, so we don't rely on it.
  - Codex: `~/.agents/skills/` (user scope, per OpenAI's docs). A community report (April 2026) says skills there stopped being discovered after an update, even with symlinks. That needs checking on the real machine.
- **The flat layout:** each agent reads `<folder>/<name>/SKILL.md`, one level deep. The VS Code/Agent Skills spec requires `name:` to equal the folder name.
- **The repo today:** 254 skills (counting only the top-most `SKILL.md`), with no folder-name collisions. But 93 skills have `name:` ≠ folder: 50 in `ui-ux/`, 39 in `mattpocock/`, and 4 local ones. These come from `pull.ps1`'s `prefix` renaming folders and leaving `name:` alone.
- **Sibling references:** skills reference siblings by relative path. `superpowers/executing-plans` uses `../subagent-driven-development/scripts/…`. `mattpocock-ea` uses `../retro/SKILL.md`, which is already broken today because the prefix renamed `retro` to `mattpocock-retro`. Families with such references: databricks 19, ui-ux 7, azure 4, cloudflare 5, mlflow 5, superpowers 2, mattpocock 2.
- **Nested skills:** `azure/microsoft-foundry/SKILL.md` routes to sub-skills by relative path (`models/deploy-model/SKILL.md`, which itself has `preset/`, `capacity/`, `customize/`). These are parts of the parent, not separate skills.
- **Tooling:** `pull.ps1` is PowerShell (5.1 and 7+, cross-platform). Pulled folders are rebuilt on every pull and never hand-edited. `local` skills are hand-edited. condiito pulls `critically-assess` from this repo by path.

## Approaches considered

1. **Flat repo, family as a name prefix.** Clone the repo straight into the skills folder. *Rejected:* the repo would have to *be* the agent's skills folder, which clashes with existing skills there, and it gives up the grouped layout.
2. **Grouped source + generated flat branch built by CI.** *Rejected:* two branches and CI to maintain, the installed copy can't be edited, and it has the same "folder must be this repo" clash.
3. **Grouped source + an installer that reconciles each agent folder.** **Chosen.** It keeps the organization, coexists with other skills, and works for any agent through a data file.

## Design

### 1. Naming: the source you know it by, then the skill (decided)

When you type `/`, the name should say where a skill comes from, using the name you'd recognize (`superpowers`, not the GitHub owner `obra`). Every skill's folder name equals its `name:` and is unique across the repo, so the installer never renames anything.

**Rule**
1. Each upstream source gets a short `label` in `sources.json`: its project name (`superpowers`, `gsap`, `shadcn`), or the person when there's no project name (`mattpocock`, `emil`). This replaces today's `prefix` field (`mattpocock-` becomes `"label": "mattpocock"`, and the `ui-ux-motion-` / `ui-ux-taste-` prefixes go).
2. A pulled skill is named `<label>-<upstream name>`, where the upstream name is the `name:` in its `SKILL.md` (falling back to its folder).
3. **No repeats:** if the label is already a hyphen-separated word of the upstream name, the name is kept as it is (`databricks-jobs`, `gsap-core`, `discover-azure-skills`, `using-superpowers`, `gpt-taste`).
4. Skills written here (`local`) get no label: a bare name means it's yours. The 4 with `name:` ≠ folder get `name:` set to the folder name (folders don't move, so condiito is unaffected).
5. The full provenance goes into metadata, not the name (step 4 below).

| Source | Label | Example |
|---|---|---|
| obra/superpowers | `superpowers` | `brainstorming` becomes `superpowers-brainstorming` |
| anthropics/skills | `anthropic` | `docx` becomes `anthropic-docx` |
| mattpocock/skills | `mattpocock` | `tdd` becomes `mattpocock-tdd` |
| emilkowalski/skills | `emil` | `animate` becomes `emil-animate` |
| greensock/gsap-skills | `gsap` | `gsap-core` (no repeat) |
| cloudflare/skills | `cloudflare` | `cf-cli` becomes `cloudflare-cf-cli` |
| databricks/databricks-agent-skills | `databricks` | `databricks-jobs` (no repeat) |
| microsoft/azure-skills | `azure` | `azure-compute` (no repeat) |
| langchain-ai/langchain-skills | `langchain` | `langchain-build-agent` (no repeat) |
| mlflow/skills | `mlflow` | as today |
| Leonxlnx/taste-skill, taste-skill-classics, imagegen-skills | `taste` (one family) | `minimalist-ui` becomes `taste-minimalist-ui` |
| one-off sources | project or author, e.g. `vercel`, `claude-bootstrap`, `wshobson`, `shreyas`, `hoodini`, `swiftui`, `shadcn`, `hallmark`, `brag`, `archify`, `graphify` | `web-design-guidelines` becomes `vercel-web-design-guidelines` |

The existing `prototype` clash resolves itself (`mattpocock-prototype`, `emil-prototype`). The longest resulting name must stay at or under 64 characters, which the check enforces.

**How `pull.ps1` applies it.** After it lays out an entry's folders (the existing logic, with `names: "frontmatter"` still deciding the upstream name), for each top-most skill folder it:
1. works out the final name with the rule above, and renames the folder;
2. sets `name:` in `SKILL.md` to that name;
3. rewrites references to siblings *within that entry*, using only that entry's own rename map (upstream name → final name), in its `.md` files: relative paths (`../retro/`, `../../requesting-code-review/`), slash invocations (`/grill-me`) and backticked bare names that exactly match a sibling's upstream name;
4. writes provenance into the frontmatter `metadata` map (allowed by the Agent Skills spec): `source` (repo URL and subdir), `upstream-name`, `commit`, and `via: killer-skills`. Because installs link to the repo, every agent folder carries it. `install.ps1 -List` prints it as a table: name, source, commit, and the targets it's installed in.

Every pull starts from a fresh upstream copy, so labels are never added twice. Repo layout is unchanged: families keep their folders (`superpowers/`, `ui-ux/ui-ux-motion-emilkowalski/`…), and only the skill folders inside get the new names.

**ui-ux-router:** this needs a one-time update to the new names, both in `references/skill-index.md` (name and folder columns) and in the text of `SKILL.md`. `check_index.py` already fails when the index disagrees with `name:` or folders, so it enforces the update.

### 2. What counts as a skill

A skill is a directory that contains `SKILL.md` and has no ancestor (below the repo root) that also contains one. Everything below it, including nested sub-skills like `microsoft-foundry/models/deploy-model/preset`, travels with the parent. Hidden directories (`.git`, `.critically-assess`) are skipped. Its install name is its folder name.

### 3. Check (`install.ps1 -Check`, also run before every install and in CI)

Duplicate install names stop the whole install (the flat namespace would be ambiguous). The per-skill rules below make the check **leave out that one skill, with a warning,** and install everything else. In CI (`-Check`), any failure fails the build. Example today: `anthropic/claude-api` has a 1077-character description. Pulled text is not shortened.

- install names are unique across the repo;
- `name:` equals the folder name;
- the name is lowercase letters, digits and hyphens, at most 64 characters;
- the description is present and at most 1024 characters.

### 4. Agents are data: `targets.json`

Copilot in VS Code reads `~/.agents/skills` (you checked this on your machine), so it's covered by the Codex folder and has no target of its own. Two targets:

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
  "skip": { "claude": [] }
}
```

**Auto-detection.** Each target is `auto` by default: it's used if any of its `detect` signs is true. There are three kinds of sign: a folder exists, a command is on PATH, or a file pattern matches. A git-ignored `targets.local.json` can force a target `on` or `off` on one machine, and `-Target <name>` runs one target regardless of detection. If a target that was installed before is no longer detected, nothing is deleted: the run reports what's left there and how to remove it (`-Uninstall -Target <name>`). Adding an agent later is one entry in this file.

- `~` expands to the user's home on every OS. A path may also be given per OS (`"path": {"windows": …, "default": …}`).
- `mode` is `link` (default) or `copy`, per target, so an agent that doesn't follow links falls back to copying.
- `skip` lists skill names to leave out per target, for example skills that a plugin already provides there.
- The check also warns, per target, when an installed skill references (by relative path) a sibling that is skipped or missing in that target, including `../../x/` references from inside `references/`.

### 5. Reconcile, per target

Each target folder holds one record file, `.killer-skills.json`, with: the repo path, and for each installed skill its name, mode, source path, and (for copies) a content hash. Each copied skill also carries a tiny `.killer-skills` marker file. Links identify themselves by pointing into the repo. So if the record is lost, our installs can still be recognized and nothing is orphaned.

The installer compares the **desired** set (skills in the repo, minus `skip`) with the **owned** set (the record):

| Case | Action |
|---|---|
| desired, not owned, path free | add |
| desired, not owned, a folder with that name exists | **conflict:** skip and warn. `-Adopt` backs up the existing folder, then takes it over |
| owned and desired, link | nothing (or re-point it if the link target moved) |
| owned and desired, copy | refresh if the repo content changed. If the installed copy was edited by hand (hash ≠ record), back it up first |
| owned, no longer desired (removed upstream, renamed, or skipped) | remove exactly that entry. A hand-edited copy goes to a backup instead of being deleted |
| not owned, not desired | never touched |

- Backups go to `<target>/../.killer-skills-backup/<timestamp>/`, outside the skills folder so agents don't load them.
- The record is written after each change, so a run that is interrupted can simply be run again.
- **Removing a link:** delete only the link entry itself (`[System.IO.Directory]::Delete(path, $false)` for a junction, `unlink` for a symlink). Never use a recursive delete on a link. There's a test for this.
- **Link kind:** directory junction on Windows (no admin or Developer Mode needed), symlink on macOS/Linux.
- **Relative paths across links:** sibling references (`../x/`) resolve either inside the agent folder, where `x` is also installed under the same name, or inside the repo family folder, where `x` sits next to the skill. Both work.

### 6. Command line

```
pwsh ./install.ps1                 # check, then sync every enabled target
pwsh ./install.ps1 -WhatIf         # print the plan only: +add -remove ~update !conflict per target
pwsh ./install.ps1 -Target codex   # one target
pwsh ./install.ps1 -Adopt          # take over same-named folders (after backing them up)
pwsh ./install.ps1 -Uninstall      # remove everything we own from every target, leave the rest
pwsh ./install.ps1 -Check          # validation only (CI)
pwsh ./install.ps1 -List           # every skill: name, source, commit, targets installed in
pwsh ./install.ps1 -InstallHook    # add git post-merge / post-checkout hooks that run the sync
```

It runs on Windows PowerShell 5.1 and PowerShell 7+, like `pull.ps1`. Output is a per-target summary line and then one line per change.

### 7. Staying in sync

- `pull.ps1` runs the sync at its end, after a successful pull.
- `-InstallHook` writes `.git/hooks/post-merge` only (no `post-checkout`), so a plain `git pull` syncs too. The hook syncs only when the default branch is checked out, so switching to a feature branch or an old commit never strips skills from the agents. A hook failure prints a warning and never fails the git operation. A manual run on another branch works, but warns first. The hooks are opt-in and local, so nothing is committed into `.git`.
- With links, edits and updates to existing skills show up immediately. The sync only matters for added and removed skills.

### 8. Setup in one command, and docs an LLM can follow (decided)

**`bootstrap.ps1`**, run from GitHub with one line:

```powershell
irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1 | iex
```

1. It needs `git`.
2. If `~/.killer-skills` doesn't exist, it clones the repo there. If it's already a clone of the same repo, it runs `git pull --ff-only`. If it's anything else, it stops and explains.
3. It runs `install.ps1`.
4. It offers the git hook: `-Hook` installs it, `-NoHook` skips it, and otherwise it asks, but **only if the session is interactive**. A non-interactive run, such as an LLM running it, never waits for input. It prints the command to run instead.

Re-running the same line is how you update. `-Repo <url>` (for forks) and `-Dir <path>` change the defaults. With `irm | iex`, parameters are passed as `& ([scriptblock]::Create((irm <url>))) -Hook`.

**Docs:**
- `README.md`: a short, task-shaped page with Quick start, Update / Remove, What's inside, Naming and Maintaining.
- `docs/install.md`: written so an LLM can follow it without guessing. It has the exact commands per OS, what success prints, exit codes, how to verify (`install.ps1 -List`), and a troubleshooting table (symptom, cause, command).
- `docs/maintaining.md`: `pull.ps1`, the `sources.json` fields, and adding a skill (moved out of the README).
- `AGENTS.md` at the repo root: what the repo is, the rule that an agent asked to install, update or remove these skills follows `docs/install.md`, and the rule that pulled folders are never hand-edited.
- `CLAUDE.md`: one line, `@AGENTS.md`.
- `install.ps1 -Json`: prints the result as JSON (per target: added, removed and conflicts, plus skipped skills), so an agent can check the outcome without parsing text.

### 9. Tests

Pester tests, run against temporary folders, never real home folders:

- add, update, remove, rename;
- a conflict with a foreign folder; `-Adopt` with a backup;
- a hand-edited copy is backed up, not deleted;
- removing a junction or symlink leaves the repo's files intact;
- a lost record falls back to recognizing links and markers;
- `-WhatIf` changes nothing;
- the pull-time normalization: name rewrite and sibling-reference rewrite.

The checker runs over the real repo in CI.

## Decided by you

- Everything goes global; no subset.
- Approach B: keep the repo grouped, and install with a script.
- Agent-agnostic, through a data file.
- Targets now: Claude Code (`~/.claude/skills`), and Codex + VS Code Copilot (both read `~/.agents/skills`).
- Sync must handle removals precisely and never touch foreign skills.
- Naming: `<recognizable source label>-<skill>` for pulled skills, a bare name for your own (section 1).

## My calls (correct any)

- The per-source labels in the naming table, including the one-off ones, and the shared `taste` label.
- Bare-name rewriting is limited to exact matches of a sibling's upstream name in backticks or after `/`. Prose mentions without backticks are left alone.
- Skills that a plugin also provides: the `skip` list starts empty, and `-WhatIf` prints a note for any installed plugin whose skill names match ours (Claude Code plugins under `~/.claude/plugins`), so you can decide.
- Link mode by default (instant updates); copy mode is available per target.
- Auto-detection signs per target, as listed in section 4. A target that's no longer detected is reported, never cleaned up automatically.
- PowerShell for the installer, matching `pull.ps1`.
- Windows is the primary OS to test (assumed from `pull.ps1`). macOS/Linux are supported through symlinks.

## Left to the builder

- Verify on the real machine, with a throwaway probe skill: whether Codex and Copilot discover linked skills in `~/.agents/skills` (otherwise set that target to `copy`), and whether Claude Code follows junctions.
- The exact format of the record file, and the hashing method for copies.
- Wording of the output.
