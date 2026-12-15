# Subagent types, models, and dispatch rules

Reference for steps 5 and 7 of [`SKILL.md`](SKILL.md).

This file can go stale. The live `Task` tool description in the current session
holds the real `subagent_type` enum and the real `model` list. Read that
description first. Follow the live lists when they differ from this file.

## Cost default

Keep swarm cost low. Pick models from two families only, unless the user names
a different model.

1. Confirm the live `Task` model list in this session.
2. **Light node** — pick the latest **Composer** slug on that list. As of this
   writing: `composer-2.5`.
3. **Complex node** — pick the latest **Grok** slug on that list. As of this
   writing: `cursor-grok-4.6-xhigh`.
4. **User-named model** — use that slug when it is on the live list. Do not
   substitute. If it is missing, stop.
   Then report the live list.

How to resolve "latest" on the live list:

- Composer: slugs that start with `composer-`. Pick the highest version.
- Grok: slugs that contain `grok`. Pick the highest version.

Do not route to Claude, GPT, or Gemini unless the user names that model.

Light vs complex:

- Light: scoped coding, docs, refactor, completion-shaped work, cheap
  research follow-up.
- Complex: tricky logic, high correctness risk, architecture, long-context
  analysis across many files.

Purpose-built types (`explore`, `shell`, `bugbot`, `security-review`,
`ci-investigator`) keep their own invocation. Do not set `model` on them
unless the user names one.

## Subagent types

| Type | Use it for |
|---|---|
| `generalPurpose` | A well-scoped coding, writing, or multi-step node. This is the default. |
| `explore` | Read-only research. Codebase mapping, "where is X", "how does Y work". Runs on a fast default model. |
| `shell` | Ops-only work. Commands, git plumbing, environment setup. No coding judgment. |
| `cursor-guide` | A question about how Cursor itself works. Rare inside a swarm. |
| `ci-investigator` | Root cause of one failing CI check on a pull request. |
| `bugbot` | Bug-focused review of a finished diff. |
| `security-review` | Security review of a finished diff. Auth, secrets, permissions, data handling. |
| `best-of-n-runner` | A node with an uncertain approach. It runs each candidate in its own worktree. It carries built-in worktree isolation. |

Use `best-of-n-runner` to race approaches. Use manual worktrees to partition
work.

## Live model list

Pass only a slug from this list:

`inherit` · `claude-4.6-sonnet-medium-thinking` ·
`claude-opus-4-7-thinking-xhigh` · `claude-opus-5-thinking-high` ·
`composer-2.5` · `cursor-grok-4.5-high` · `cursor-grok-4.6-xhigh` ·
`gemini-3.1-pro` · `gpt-5.3-codex` · `gpt-5.4-xhigh` ·
`gpt-5.5-extra-high` · `gpt-5.6-sol-medium`

`inherit` keeps the Supervisor model. Leave `model` unset. The effect matches
`inherit`.

## Model miss

Two cases. Handle them apart.

- **The user names a model that is not on the live list.** Stop. Report the live
  list. Wait for the user's choice. Do not substitute a model.
- **The cost default names a Composer or Grok slug that is not on the live
  list.** Pick the latest remaining slug in that family. If the family is
  empty, stop.
  Then ask the user. Record the substitution in the final report.

## Routing table

| Node nature | subagent_type | Model | Why |
|---|---|---|---|
| Plan and decompose the DAG | none — you, the Supervisor | your current model | The lead holds the context. Do not spawn a subagent to plan. |
| Map a codebase or answer "where is X" | `explore` | omit, or `inherit` | Read-only work is cheap. The fast default fits it. |
| Light coding, docs, refactor, or completion-shaped work | `generalPurpose` | latest Composer (`composer-2.5`) | Cost default for light nodes. |
| Complex logic, architecture, or long-context analysis | `generalPurpose` | latest Grok (`cursor-grok-4.6-xhigh`) | Cost default for complex nodes. |
| User names a model | `generalPurpose` | the named live slug | User override. Do not substitute. |
| Review a finished diff for bugs | `bugbot` | its own fixed invocation; do not set `model` | Purpose-built review subagent. |
| Review a security-sensitive diff | `security-review` | its own fixed invocation; do not set `model` | Purpose-built security review subagent. |
| Ops-only node | `shell` | omit | No coding judgment. Keep it cheap. |
| Race two or three approaches | `best-of-n-runner` | latest Composer and latest Grok, unless the user names slugs | Cost default. Built-in worktree per candidate. |
| Diagnose one failing CI check | `ci-investigator` | its own fixed invocation | Purpose-built. Do not rebuild its job in `generalPurpose`. |

## Live `Task` dispatch rules

- **Multitask Mode.** Set `run_in_background: true` for every node.
- **`environment`.** Keep the default `local`. Set `environment: "cloud"` only
  when the user asks for a cloud subagent. A cloud subagent works on its own
  branch and its own VM. Follow the user's instruction on the branch afterward.
- **`bugbot` and `security-review`.** Copy the fixed prompt shape from the `Task`
  tool description. Launch one such subagent per review. Launch it after the
  node it reviews. Never launch it in parallel with that node.
- **Agent names.** Write a subagent as `[Name](id)` in the chat. Do not write
  "the agent" or "the worker".
- **Model substitution.** Judge every node on its output contract. Do not judge
  it on the model that produced it. Record each substitution in the final
  report.
