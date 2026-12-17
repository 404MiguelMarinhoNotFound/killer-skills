# killer-skills

One place for all my agent skills, installed into every coding agent I use with one command. Each skill is a folder with a `SKILL.md` that Claude Code, Codex and VS Code Copilot load. Most are pulled from their upstream repos by `pull.ps1`, so they stay current. The rest are written here.

## Quick start

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1 | iex
```

macOS or Linux (needs PowerShell 7):

```sh
pwsh -c "irm https://raw.githubusercontent.com/404MiguelMarinhoNotFound/killer-skills/main/bootstrap.ps1 | iex"
```

This clones the repo to `~/.killer-skills` and links every skill into `~/.claude/skills` (Claude Code) and `~/.agents/skills` (Codex and VS Code Copilot), for whichever of those agents are installed. It never touches skills it didn't put there. Then type `/superpowers-` in your agent.

Full guide, with every option, the expected output and troubleshooting: [docs/install.md](docs/install.md).

## Update / Remove

- **Update:** run the same line again, or `git -C ~/.killer-skills pull` if you accepted the hook. Added skills appear, removed ones disappear, and edits show up at once.
- **Remove:** `pwsh ~/.killer-skills/install.ps1 -Uninstall`, then delete `~/.killer-skills`.

## What's inside

About 255 skills, in three groups.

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

**Written here.** Kept by hand and never touched by a pull: `critically-assess`, `humanizer`, `ui-ux-router`, `ui-ux-design`, `ui-ux-pro-max`, plus a set of general ones (git, GitHub, SEO, PDFs, slides, prompting, Databricks agents, LangChain architecture, OOP, CVs and more).

**The UI-UX router.** With 50+ UI-UX skills that overlap and sometimes disagree, `ui-ux-router` tells an agent which one to use for a request, how to pair them and which rules win. Start there for any design work.

`sources.json` is the full list of where every pulled folder comes from, and `sources.lock.json` the commit each one is at.

## Naming

Agents see one flat list, so every pulled skill starts with the name of the source you know it by: `superpowers-brainstorming`, `emil-animate`, `mattpocock-tdd`. When the source's name is already in the skill's name, it isn't repeated (`gsap-core`). Skills written here have bare names (`humanizer`). Each pulled skill also records its exact source and commit under `metadata:`, and `install.ps1 -List` shows them.

## Maintaining

`pull.ps1` refreshes the pulled skills from `sources.json`; skills written here are edited by hand. How to pull, add a skill, and the checks to run before committing: [docs/maintaining.md](docs/maintaining.md).
