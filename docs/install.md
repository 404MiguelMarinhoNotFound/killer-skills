# Installing killer-skills

This guide is written so that a person or an AI agent can follow it exactly. Every step is a literal command, followed by what success looks like.

The installer puts every skill in this repo into the skills folders that your coding agents read, and keeps those folders in sync with the repo. It only ever changes what it put there itself.

| Agent | Folder it reads | Filled when |
|---|---|---|
| Claude Code (CLI and VS Code extension) | `~/.claude/skills` | `~/.claude` exists, or `claude` is on PATH |
| Codex | `~/.agents/skills` | `~/.codex` exists, or `codex` is on PATH |
| VS Code GitHub Copilot | `~/.agents/skills` | the Copilot Chat extension is installed (`~/.vscode/extensions/github.copilot-chat-*`, or the Insiders folder) |

`~` is your home folder: `C:\Users\<you>` on Windows, `/Users/<you>` on macOS, `/home/<you>` on Linux.

Requirements: `git`, and PowerShell. Windows has Windows PowerShell 5.1 built in; PowerShell 7 (`pwsh`) works everywhere. On macOS and Linux, install PowerShell 7 first.

## 1. Quick start

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1 | iex
```

macOS or Linux:

```sh
pwsh -c "irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1 | iex"
```

This does three things:

1. It clones the repo to `~/.killer-skills`. If the folder is already there, it runs `git pull` instead.
2. It runs `~/.killer-skills/install.ps1`, which links every skill into each agent folder it detects.
3. It offers the git hook that re-syncs after every `git pull`. In an interactive window it asks `[Y/n]`. When nothing can answer (an AI agent running it), it doesn't ask: it prints the command to run instead.

Successful output looks like this:

```
cloning https://github.com/404MiguelMarinhoNotFound/killer-skills.git into C:\Users\you\.killer-skills
skipped anthropic-claude-api: description is 1068 characters, over 1024 (ignored)
claude   C:\Users\you\.claude\skills  +254 added  ~0 updated  -0 removed  !0 conflicts
  + anthropic-docx
  ...
agents   C:\Users\you\.agents\skills  +254 added  ~0 updated  -0 removed  !0 conflicts
  ...
killer-skills ready: C:\Users\you\.killer-skills at 4b9bfe4
```

Then type `/superpowers-` in Claude Code, Codex or Copilot to see the skills. Restart the agent if it was already open.

## 2. What it changes, and nothing else

| Path | What |
|---|---|
| `~/.killer-skills/` | The clone of this repo. The skills are links into it, so don't delete it while skills are installed. |
| `~/.claude/skills/<skill>` and `~/.agents/skills/<skill>` | One link per skill: a directory junction on Windows, a symlink elsewhere. |
| `~/.claude/skills/.killer-skills.json` and `~/.agents/skills/.killer-skills.json` | The installer's record of what it put in that folder. |
| `~/.claude/.killer-skills-backup/` and `~/.agents/.killer-skills-backup/` | Only created when something has to be backed up (see `-Adopt`, and copy mode). |
| `~/.killer-skills/.git/hooks/post-merge` | Only if you accept the hook. |

Skills that are already in those folders and were not put there by the installer are never changed or deleted, even when they have the same name as one of ours.

## 3. Verify

```powershell
pwsh ~/.killer-skills/install.ps1 -List
```

This prints one row per skill: `Name`, `Source` (the upstream repo, or `local`), `Commit`, and `Installed in` (the targets it is installed in). On Windows without PowerShell 7, use `powershell -File $HOME\.killer-skills\install.ps1 -List`.

For a result a program can read:

```powershell
pwsh ~/.killer-skills/install.ps1 -WhatIf -Json
```

This prints one JSON document. Check that:
- `ok` is `true`;
- every agent you use has `active: true` under `targets`;
- `conflicts` is `0` for each target.

`-WhatIf` means nothing is changed.

## 4. Update

Run the quick-start line again. Or, if you accepted the hook:

```sh
git -C ~/.killer-skills pull
```

On a pull, the installer adds new skills, removes skills that were removed from the repo, and re-points links if the repo moved. Changes inside existing skills show up immediately, because they are links. The hook only syncs when the `main` branch is checked out.

## 5. Remove

```powershell
pwsh ~/.killer-skills/install.ps1 -Uninstall
```

This removes every skill the installer put in any agent folder, and nothing else. Then delete the `~/.killer-skills` folder.

## 6. Options

`install.ps1`:

| Parameter | Effect |
|---|---|
| (none) | Check the skills, then sync every detected target. |
| `-WhatIf` | Print what would change; change nothing. Each line starts with `would:`. |
| `-Target claude` / `-Target agents` | Only that target, even if it isn't detected. |
| `-Adopt` | When a folder with one of our names already exists, back it up to `.killer-skills-backup` and install ours in its place. |
| `-Uninstall` | Remove what the installer put in the targets (all of them, or just `-Target`). |
| `-Check` | Validate the skills only. Exit 1 if one would be left out (except names in `checkIgnore`) or two share a name. |
| `-List` | Table of skills, sources, commits and targets. |
| `-Json` | Print the result as one JSON document (works with `-WhatIf`, `-Check` and `-List`). |
| `-InstallHook` | Write `.git/hooks/post-merge`, which syncs after every `git pull` on `main`. |

`bootstrap.ps1`:

| Parameter | Effect |
|---|---|
| `-Repo <your-fork-url>` | Clone a fork instead of this repo. |
| `-Dir <path>` | Clone into another folder instead of `~/.killer-skills`. |
| `-Hook` / `-NoHook` | Install the hook, or don't, without asking. |
| `-WhatIf` | Clone or pull, then show what the install would change. |

To pass parameters to the one-liner:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1))) -Hook
```

**Per-machine settings** go in `~/.killer-skills/targets.local.json`, which git ignores. For example:

```json
{
  "targets": {
    "agents": { "state": "on", "mode": "copy" },
    "claude": { "state": "off" }
  },
  "skip": { "claude": ["superpowers-brainstorming"] }
}
```

- `state` is `auto` (the default: use the target if it's detected), `on` or `off`.
- `mode` is `link` (the default) or `copy`. Copy mode is for agents that don't follow links. Copies don't update on `git pull` until the installer runs. A copy you edited by hand is backed up, never deleted.
- `skip` lists skill names to leave out of that target, for example ones a plugin already provides.
- `path` changes the folder.

**Adding another agent** is one entry under `targets` in `targets.json`, with a `path`, and `detect` signs of the form `{"dir": "~/.x"}`, `{"command": "x"}` or `{"glob": "~/.x/ext-*"}`.

## 7. Exit codes

| Code | Meaning |
|---|---|
| 0 | Success. Conflicts are reported in the output and in `-Json`, but don't fail the run. |
| 1 | `-Check` found a problem; two skills share a name; or an error occurred. The message says which. |
| 64 | PowerShell couldn't find the script (wrong path). |

The git hook always exits 0, so a sync problem never blocks a `git pull`.

## 8. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `! <name>: exists, not installed by killer-skills` | A folder with that name was already in the agent folder. | Keep yours, or run `install.ps1 -Adopt` to back it up and use ours. |
| `? <name>: replaced by something else; left in place and no longer tracked` | You replaced one of our installed skills with your own folder or link. | Nothing: yours is kept. To use ours again, move yours away, or run `install.ps1 -Adopt`. |
| `<target> not detected, skipped` for an agent you use | Its detection sign isn't found. | Add `{"targets": {"<target>": {"state": "on"}}}` to `targets.local.json`, then run `install.ps1`. |
| Skills don't show up in Codex or Copilot | The agent doesn't follow links. | Set `"mode": "copy"` for `agents` in `targets.local.json`, then run `install.ps1`. |
| A `git pull` didn't add or remove skills | The hook isn't installed, or the checked-out branch isn't `main`. | Run `install.ps1 -InstallHook`, or run `install.ps1` once by hand. |
| `could not update ~/.killer-skills` | Local changes or commits conflict with the pull. | Resolve them in `~/.killer-skills` (`git status`), then run the quick-start line again. |
| `... exists and is not a clone of ...` | `~/.killer-skills` is some other folder. | Move it away, or pass `-Dir <path>`. |
| `note: <skill> also comes from a Claude Code plugin` | A Claude Code plugin ships the same skill, so Claude would load it twice. | Add that name to `skip.claude` in `targets.local.json`. |
| `warning: <target>: <skill> references '<other>', which is not installed there` | A skill links to a sibling that is skipped in that target. | Stop skipping the sibling, or accept that link won't resolve. |
| `skipped anthropic-claude-api: ... over 1024 (ignored)` | Its upstream description is longer than agents accept. | Nothing to do; it is left out on purpose. |
