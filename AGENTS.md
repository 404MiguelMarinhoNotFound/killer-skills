# killer-skills: notes for agents

This repo holds about 255 agent skills (folders with a `SKILL.md`), pulled from upstream repos or written here, plus the scripts that install them into agents' skills folders.

## Layout

- Families are folders (`superpowers/`, `azure/`, `ui-ux/ui-ux-motion-emilkowalski/`, ...). They organize the repo; agents never see them.
- Each skill is a folder whose name equals its `name:`. Pulled skills are named `<label>-<skill>` (`superpowers-brainstorming`); skills written here have bare names (`humanizer`).
- `sources.json` says where every pulled folder comes from (`skills`) and which folders are written here (`local`). `sources.lock.json` records upstream commits and names.
- `pull.ps1` refreshes pulled skills. `install.ps1` installs and syncs them into agent folders, as described in `targets.json`. `bootstrap.ps1` is the one-command setup.
- `tools/` holds the PowerShell modules, `tests/` the Pester tests, `docs/` the guides.

## Rules

- To install, update, verify or remove these skills on a machine, follow `docs/install.md` exactly. Use `-WhatIf -Json` to check before and after.
- Never hand-edit a pulled folder: the next pull deletes it. Change `sources.json` and run `pwsh ./pull.ps1 <key>`.
- Skills written here are listed under `local` in `sources.json`; edit those directly.
- Don't rename or move `critically-assess`: other repos pull it by path.
- Before committing, run and pass:
  - `pwsh ./install.ps1 -Check`
  - `pwsh -c "Invoke-Pester tests"`
  - `python ui-ux-router/scripts/check_index.py` (any UI-UX change needs this)
- Scripts must run on Windows PowerShell 5.1 and PowerShell 7+: no `??`, no `?:`, no `ForEach-Object -Parallel`.
- How to pull, add a skill, the naming rule and the router: `docs/maintaining.md`.
