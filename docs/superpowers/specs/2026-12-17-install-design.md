# Installing killer-skills into agent skills folders

Date: 2026-12-17
Status: design, awaiting approval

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

### 1. Names are made correct in the repo, at pull time

So that the installer never has to rename anything, every skill's folder name must be globally unique and equal to its `name:`.

- `pull.ps1` gains a normalization step for entries that use `prefix`. After moving the folders it:
  1. sets `name:` in each `SKILL.md` to the final folder name;
  2. rewrites references to siblings *within that entry*, using only that entry's own rename map (upstream name → final folder): relative paths (`../retro/` becomes `../mattpocock-retro/`), slash invocations (`/grill-me`) and backticked bare names. This fixes the references that are broken today.
  - Order (builder's call, recorded): work out the final folder first (the upstream folder, or `name:` with `names: "frontmatter"`, then add the prefix unless it's already there), then set `name:` to it. Every pull starts from a fresh upstream copy, so the prefix is never added twice.
- Entries without `prefix` keep the upstream names, which already match.
- The 4 local skills with mismatches get `name:` edited to equal their folder. Folders don't move, so condiito is unaffected.
- **Open, see the question below:** `ui-ux-router` names skills by their *upstream* names (`gsap-core`, `animate`) in `references/skill-index.md`, and `check_index.py` fails when those differ from `name:`. It locates skills by the *prefixed* folder (`~/.claude/skills/<folder>/` fallback). Whichever naming policy is chosen, the router gets a one-time hand update, which the checker enforces.
- If the policy flips to "folder = upstream name" instead, the one existing name collision (`prototype`: mattpocock and Emil) must be resolved.

### 2. What counts as a skill

A skill is a directory that contains `SKILL.md` and has no ancestor (below the repo root) that also contains one. Everything below it, including nested sub-skills like `microsoft-foundry/models/deploy-model/preset`, travels with the parent. Hidden directories (`.git`, `.critically-assess`) are skipped. Its install name is its folder name.

### 3. Check (`install.ps1 -Check`, also run before every install and in CI)

Duplicate install names stop the whole install (the flat namespace would be ambiguous). The per-skill rules below make the check **leave out that one skill, with a warning,** and install everything else. In CI (`-Check`), any failure fails the build. Example today: `anthropic/claude-api` has a 1077-character description. Pulled text is not shortened.

- install names are unique across the repo;
- `name:` equals the folder name;
- the name is lowercase letters, digits and hyphens, at most 64 characters;
- the description is present and at most 1024 characters.

### 4. Agents are data: `targets.json`

```json
{
  "targets": {
    "claude":  { "path": "~/.claude/skills",  "mode": "link", "enabled": true },
    "codex":   { "path": "~/.agents/skills",  "mode": "link", "enabled": true },
    "copilot": { "path": "~/.copilot/skills", "mode": "link", "enabled": false,
                 "note": "Copilot also reads ~/.claude/skills and ~/.agents/skills; enabling this would show each skill again" }
  },
  "skip": { "claude": [] }
}
```

- `~` expands to the user's home on every OS. A path may also be given per OS (`"path": {"windows": …, "default": …}`).
- `mode` is `link` (default) or `copy`, per target, so an agent that doesn't follow links falls back to copying.
- `skip` lists skill names to leave out per target, for example skills that a plugin already provides there.
- The check also warns, per target, when an installed skill references (by relative path) a sibling that is skipped or missing in that target, including `../../x/` references from inside `references/`.
- **Avoiding duplicates:** Copilot appears to read `~/.claude/skills` and `~/.agents/skills` too, so by default we install into those two and *not* into `~/.copilot/skills`. Whether Copilot then shows a skill twice (once from each folder) is checked on the real machine. If it does, the fix is a `skip` or `enabled` change in this file.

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
pwsh ./install.ps1 -InstallHook    # add git post-merge / post-checkout hooks that run the sync
```

It runs on Windows PowerShell 5.1 and PowerShell 7+, like `pull.ps1`. Output is a per-target summary line and then one line per change.

### 7. Staying in sync

- `pull.ps1` runs the sync at its end, after a successful pull.
- `-InstallHook` writes `.git/hooks/post-merge` only (no `post-checkout`), so a plain `git pull` syncs too. The hook syncs only when the default branch is checked out, so switching to a feature branch or an old commit never strips skills from the agents. A hook failure prints a warning and never fails the git operation. A manual run on another branch works, but warns first. The hooks are opt-in and local, so nothing is committed into `.git`.
- With links, edits and updates to existing skills show up immediately. The sync only matters for added and removed skills.

### 8. Tests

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
- Targets now: VS Code Copilot, Claude Code, Codex.
- Sync must handle removals precisely and never touch foreign skills.

## My calls (correct any)

- Names are fixed in the repo at pull time (rewrite `name:` and sibling references), and prefixes are kept. The alternative, dropping prefixes, would bring back generic names like `tdd`, `pr` and `animate`, which are likely to collide, and would force a rewrite of `ui-ux-router`.
- Link mode by default (instant updates); copy mode is available per target.
- Install into `~/.claude/skills` + `~/.agents/skills` only. `~/.copilot/skills` is off by default to avoid duplicates in Copilot.
- PowerShell for the installer, matching `pull.ps1`.
- Windows is the primary OS to test (assumed from `pull.ps1`). macOS/Linux are supported through symlinks.

## Left to the builder

- Verify on the real machine, with a throwaway probe skill: which folders Copilot reads, and whether it shows duplicates; whether Codex discovers linked skills (otherwise set `codex` to `copy`); whether Claude Code follows junctions.
- The exact format of the record file, and the hashing method for copies.
- Wording of the output.
- The README section on installing, which replaces the current "By hand" bullet.
