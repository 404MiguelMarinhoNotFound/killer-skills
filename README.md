# killer-skills

One place for all my agent skills. Each skill is a folder with a `SKILL.md` that Claude Code, Codex and other agents can load. Most are pulled from their upstream repos by `pull.ps1`, so they stay current. The rest are written here.

> **Keep this repo private.** `humanizer/references/` holds purchased, copyrighted books and articles. Never make the repo public or copy that folder anywhere public.

## What's inside

About 260 skills, in three groups.

**Pulled from upstream.** Each family sits in its own folder:

| Folder | What it covers | Upstream |
|---|---|---|
| `anthropic/` | Documents (docx, pdf, pptx, xlsx), skill and MCP building, frontend design, art | anthropics/skills |
| `superpowers/` | Engineering workflow: brainstorm, plan, TDD, debugging, code review, worktrees | obra/superpowers |
| `mattpocock/` | Specs, tickets, grilling a plan, TDD, handoffs, writing for agents | mattpocock/skills |
| `cloudflare/` | Workers, Durable Objects, Wrangler and the rest of the platform | cloudflare/skills |
| `azure/` | Deploying to and operating on Azure, Foundry, Entra | microsoft/azure-skills |
| `databricks/` | Apps, jobs, pipelines, Unity Catalog, model serving, Genie | databricks/databricks-agent-skills |
| `mlflow/` | Tracing, evaluation and debugging agents with MLflow | mlflow/skills |
| `langgraph/` | Building, tracing and evaluating LangChain agents | langchain-ai/langchain-skills |
| `brag/`, `archify/`, `graphify/` | Smaller single-purpose skills | their own repos |
| `ui-ux/` | Look, layout, motion (Emil Kowalski, GSAP), the taste skills, shadcn, responsive and mobile web, PWA, SwiftUI | several, see `sources.json` |

**Written here.** Kept by hand and never touched by a pull: `critically-assess`, `humanizer`, `ui-ux-router`, `ui-ux/ui-ux-design`, `ui-ux/ui-ux-pro-max`, plus a set of general ones (git, GitHub, SEO, PDFs, slides, prompting, Databricks agents, LangChain architecture, OOP, CVs and more).

**The UI-UX router.** With 50+ UI-UX skills that overlap and sometimes disagree, `ui-ux-router` tells an agent which one to use for a request, how to pair them and which rules win. Start there for any design work.

`sources.json` is the full list of where every pulled folder comes from, and `sources.lock.json` the commit each one is at.

## Using the skills

Pick the skills you want rather than loading all of them: every installed skill's description costs context.

- **In another repo:** copy them with that repo's own `pull.ps1` and `sources.json`, pointing an entry at this repo (condiito pulls `critically-assess` this way). The copy then refreshes with a pull.
- **By hand:** copy the skill folders into your agent's skills folder (for Claude Code, `~/.claude/skills/` or a project's `.claude/skills/`; for Codex, `.agents/skills/`). Copy the whole folder, not just `SKILL.md`: many skills read their `references/` and `scripts/`.

## Maintaining this repo

### Two kinds of skill

| Kind | Where it is declared | Who changes it |
|---|---|---|
| **Pulled** | An entry under `skills` in `sources.json` | Only `pull.ps1`. Never edit a pulled folder by hand: the next pull deletes and recreates it. |
| **Local** | Listed under `local` in `sources.json` | Edited here, by hand. `pull.ps1` refuses any entry that would touch a local path. |

`sources.lock.json` records the upstream commit and date of every pulled entry. It is written by `pull.ps1`; commit it with the pulled folders.

### Pulling

Needs `git` and PowerShell (Windows PowerShell 5.1, or `pwsh` 7+ on Windows, macOS or Linux). From the repo root:

```
pwsh ./pull.ps1                           # every entry
pwsh ./pull.ps1 cloudflare                # one entry
pwsh ./pull.ps1 ui-ux                     # every entry under ui-ux/
pwsh ./pull.ps1 ui-ux/ui-ux-motion-gsap   # one nested entry
```

On Windows, `powershell -File pull.ps1 ...` works too. Afterwards, review `git diff --stat`, then commit the folders and `sources.lock.json` together.

### Adding a skill

**From an upstream repo.** First check the upstream: stars, licence, last push, and read its `SKILL.md` and any scripts. A pull runs with no review, and its text becomes instructions agents follow, so only add trusted, well-starred repos or the official repo of the tool the skill is for. Then add an entry to `sources.json`:

| Field | Meaning |
|---|---|
| key | The destination folder, relative to the repo root (`cloudflare`, `ui-ux/ui-ux-shadcn`). |
| `repo` | The git URL. |
| `subdir` | The folder in the upstream repo to take. Leave out to take the whole repo. |
| `prefix` | Flatten every `SKILL.md` folder under `subdir` into the destination, adding this prefix to each name. |
| `files` | Copy only these files (paths relative to `subdir`). |
| `copy` | `[{"from", "to"}]` pairs, relative to `subdir`; can rename (e.g. `skill-agents.md` to `SKILL.md`). |
| `exclude` | Names directly under `subdir` to leave out (e.g. `.legacy`). |
| `names` | With `prefix`: `"frontmatter"` names each skill folder after the `name:` in its `SKILL.md` instead of the upstream folder name (upstream `soft-skill` becomes `ui-ux-taste-high-end-visual-design`). |
| `license` | A file at the upstream repo root (usually `LICENSE`) to copy into the destination, when `subdir` leaves it out. |

Then run `pwsh ./pull.ps1 <key>` and commit. A UI-UX skill goes under `ui-ux/` and also needs a router entry (below).

**Written here.** Create the folder with its `SKILL.md`, and add its path to `local` in `sources.json`.

### Rules the script enforces

- An entry may not equal, contain or sit inside a local path.
- An entry may not pull from this repo itself: a skill written here is local.
- An unknown name on the command line is refused, with the list of known entries.

### Layout

UI-UX skills (look, layout, motion, responsive, mobile web, PWA, design systems, brand) live under `ui-ux/`, named `ui-ux-<name>`. Skills from one upstream repo with several skills sit in a family folder: `ui-ux-motion-emilkowalski/`, `ui-ux-motion-gsap/`, `ui-ux-taste-classics/` and `ui-ux-taste-imagegen/`. Every other skill or upstream group sits at the root.

### Keeping the UI-UX router in step

`ui-ux-router` is written by hand, but it describes pulled skills, so a pull can leave it behind (a new skill it doesn't route to, a changed rule it still corrects). `pull.ps1` runs its check at the end and warns when that happens. Run it yourself before committing a router edit:

```
python ui-ux-router/scripts/check_index.py
```

It fails when a skill folder has no index entry (or the reverse), an index name differs from the skill's frontmatter name, or a total or family count is wrong. Add `--forbid <word>` (repeatable) to keep a project's name out of the router, which must stay project-agnostic. It can't tell whether a rule a skill changed upstream is still described correctly: after a pull, diff the changed UI-UX skills and re-read their index entries.

### Consumers

Other repos copy skills from here with their own `pull.ps1` and `sources.json`. condiito, for example, pulls `critically-assess` from this repo's `critically-assess` folder. Moving or renaming a folder here breaks a consumer's entry, so check consumers first.
