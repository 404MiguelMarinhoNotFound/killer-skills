# Maintaining killer-skills

## Two kinds of skill

| Kind | Where it is declared | Who changes it |
|---|---|---|
| **Pulled** | An entry under `skills` in `sources.json` | Only `pull.ps1`. Never edit a pulled folder by hand: the next pull deletes and recreates it. |
| **Local** | Listed under `local` in `sources.json` | Edited here, by hand. `pull.ps1` refuses any entry that would touch a local path. |

`sources.lock.json` records the upstream commit and date of every pulled entry. It is written by `pull.ps1`; commit it with the pulled folders.

## Pulling

Needs `git` and PowerShell (Windows PowerShell 5.1, or `pwsh` 7+ on Windows, macOS or Linux). From the repo root:

```
pwsh ./pull.ps1                           # every entry
pwsh ./pull.ps1 cloudflare                # one entry
pwsh ./pull.ps1 ui-ux                     # every entry under ui-ux/
pwsh ./pull.ps1 ui-ux/ui-ux-motion-gsap   # one nested entry
```

On Windows, `powershell -File pull.ps1 ...` works too. Afterwards, review `git diff --stat`, then commit the folders and `sources.lock.json` together.

## Adding a skill

**From an upstream repo.** First check the upstream: stars, licence, last push, and read its `SKILL.md` and any scripts. A pull runs with no review, and its text becomes instructions agents follow, so only add trusted, well-starred repos or the official repo of the tool the skill is for. Then add an entry to `sources.json`:

| Field | Meaning |
|---|---|
| key | The destination folder, relative to the repo root (`cloudflare`, `ui-ux/ui-ux-shadcn`). |
| `repo` | The git URL. |
| `subdir` | The folder in the upstream repo to take. Leave out to take the whole repo. |
| `label` | The name people know the source by (`superpowers`, `gsap`, `mattpocock`). Every skill from the entry is named `<label>-<upstream name>`; see Naming below. |
| `flatten` | `true`: move every `SKILL.md` folder under `subdir` up into the destination folder. |
| `files` | Copy only these files (paths relative to `subdir`). |
| `copy` | `[{"from", "to"}]` pairs, relative to `subdir`; can rename (e.g. `skill-agents.md` to `SKILL.md`). |
| `exclude` | Names directly under `subdir` to leave out (e.g. `.legacy`). |
| `names` | `"frontmatter"`: take each skill's upstream name from the `name:` in its `SKILL.md` instead of its upstream folder name. |
| `license` | A file at the upstream repo root (usually `LICENSE`) to copy into the destination, when `subdir` leaves it out. |

Then run `pwsh ./pull.ps1 <key>` and commit. A UI-UX skill goes under `ui-ux/` and also needs a router entry (below).

**Written here.** Create the folder with its `SKILL.md`, and add its path to `local` in `sources.json`.

## Rules the script enforces

- An entry may not equal, contain or sit inside a local path.
- An entry may not pull from this repo itself: a skill written here is local.
- An unknown name on the command line is refused, with the list of known entries.

## Naming

Agents see one flat list of skills, so a skill's name says where it comes from:

1. Each upstream source has a `label` in `sources.json`: its project name (`superpowers`, `gsap`, `shadcn`), or the person when there is no project name (`mattpocock`, `emil`).
2. A pulled skill is named `<label>-<upstream name>`.
3. No repeats: when the label is already a word of the upstream name, the name is kept (`gsap-core`, `databricks-jobs`, `using-superpowers`).
4. Skills written here have no label: a bare name means it's one of ours.
5. The folder name always equals the `name:` in `SKILL.md`, and is unique across the repo.

| Source | Label | Example |
|---|---|---|
| obra/superpowers | `superpowers` | `brainstorming` → `superpowers-brainstorming` |
| anthropics/skills | `anthropic` | `docx` → `anthropic-docx` |
| mattpocock/skills | `mattpocock` | `tdd` → `mattpocock-tdd` |
| emilkowalski/skills | `emil` | `animate` → `emil-animate` |
| greensock/gsap-skills | `gsap` | `gsap-core` (no repeat) |
| cloudflare/skills | `cloudflare` | `cf-cli` → `cloudflare-cf-cli` |

`pull.ps1` applies this on every pull: it renames each skill folder, sets `name:`, rewrites references between skills of the same entry (`../retro/` → `../mattpocock-retro/`, `/grill-me`, and backticked names), and records the provenance under `metadata:` as `ks-source`, `ks-upstream-name`, `ks-commit` and `ks-via: killer-skills`. An entry that is a single skill must use a key whose last part is that final name (`ui-ux/shadcn`, `ui-ux/vercel-web-design-guidelines`); the pull says so if it doesn't. `sources.lock.json` records each entry's upstream → final names under `names`.

## Layout

UI-UX skills (look, layout, motion, responsive, mobile web, PWA, design systems, brand) live under `ui-ux/`. Skills from one upstream repo with several skills sit in a family folder: `ui-ux-motion-emilkowalski/`, `ui-ux-motion-gsap/`, `ui-ux-taste-classics/` and `ui-ux-taste-imagegen/`. Every other skill or upstream group sits at the root. Folders organize the repo; the skill's own folder name is what agents see (see Naming).

## Keeping the UI-UX router in step

`ui-ux-router` is written by hand, but it describes pulled skills, so a pull can leave it behind (a new skill it doesn't route to, a changed rule it still corrects). `pull.ps1` runs its check at the end and warns when that happens. Run it yourself before committing a router edit:

```
python ui-ux-router/scripts/check_index.py
```

It fails when a skill folder has no index entry (or the reverse), an index name differs from the skill's frontmatter name, or a total or family count is wrong. Add `--forbid <word>` (repeatable) to keep a project's name out of the router, which must stay project-agnostic. It can't tell whether a rule a skill changed upstream is still described correctly: after a pull, diff the changed UI-UX skills and re-read their index entries.

## Consumers

Other repos copy skills from here with their own `pull.ps1` and `sources.json`. condiito, for example, pulls `critically-assess` from this repo's `critically-assess` folder. Moving or renaming a folder here breaks a consumer's entry, so check consumers first.

## Checks before committing

```
pwsh ./install.ps1 -Check
pwsh -c "Invoke-Pester tests"
python ui-ux-router/scripts/check_index.py
```

CI (`.github/workflows/check.yml`) runs all three on Linux and Windows, plus the install tests on Windows PowerShell 5.1. `install.ps1 -Check` fails on a skill it would leave out, except names listed in `checkIgnore` in `targets.json` (today `anthropic-claude-api`, whose upstream description is longer than the 1024-character limit; it is not installed).
