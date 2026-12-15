# Run file, node contract, and worktree commands

Reference for steps 4, 6, and 7 of [`SKILL.md`](SKILL.md).

## Where the run file lives

Write the run file to `.cursor/tmp/swarm/<run-id>/dag.md` before you dispatch
anything. Use a short timestamp slug for `<run-id>`, for example
`20260728-refactor-billing`.

The run file is your durable record. Read it back when you check a node. Do not
rely on your memory of the chat.

## Run file template

````markdown
# Swarm run: <run-id>

## Goal

<one paragraph: what the whole run delivers>

## Base

<the branch every root node branches from. This is the user's current branch in
most runs. Confirm it. It is not always main or master.>

## Graph

```mermaid
graph TD
  A[node-a: parse config] --> C[node-c: apply migration]
  B[node-b: fetch schema] --> C
  C --> D[node-d: update docs]
```

## Nodes

| id | goal | depends_on | subagent_type | model | scope | worktree | branch | status |
|---|---|---|---|---|---|---|---|---|
| node-a | ... | — | generalPurpose | composer-2.5 | src/config/** | ../repo-worktrees/node-a | swarm/<run-id>/node-a | pending |
| node-b | ... | — | explore | omit | read-only | none — read-only | — | pending |
| node-c | ... | node-a, node-b | generalPurpose | cursor-grok-4.6-xhigh | src/migrations/** | ../repo-worktrees/node-c | swarm/<run-id>/node-c (from node-a) | pending |
| node-d | ... | node-c | generalPurpose | composer-2.5 | docs/** | ../repo-worktrees/node-d | swarm/<run-id>/node-d | pending |

## Rounds

Cap: <n> dispatch rounds.
````

Update the `status` column as the run advances. Use this vocabulary:
`pending` → `dispatched` → `reviewing` → `merged`, `fix`, or `failed`.

A read-only node needs no worktree. It writes nothing. It cannot collide.
Record `none — read-only` in the worktree column.

## Node contract

Write every dispatch prompt in this shape. Keep it self-contained. Never write
"see above", "as discussed", or any phrase that assumes shared context.

```
Goal: <one sentence>

Context: <every fact the node needs, quoted in full. Include the parent node
  artifacts and the relevant part of the original task. Quote them; do not
  reference them.>

Output contract: <the exact artifact that proves the node is done. Example: "a
  passing test file at tests/test_x.py". Example: "src/config/schema.py holds
  the new field and the existing tests still pass". Never write "make
  progress".>

Scope: you may write only under <path(s)>. Do not write anywhere else.

Working directory: <absolute worktree path>

Branch: <branch name>. It is created and checked out for you.

Do not spawn a nested DAG.

When done: commit on this branch with a clear message. Report what you changed
  and why.
```

## Worktree and branch commands

Naming rule. Branch: `swarm/<run-id>/<node-id>`. Worktree: a sibling folder at
`../<repo-name>-worktrees/<node-id>`. A sibling folder keeps `git status` clean
in the main tree. Add the worktree root to `.gitignore` first when you must nest
it inside the repo.

```bash
# From the repo root. <base-branch> is the parent node's branch, or the run base.
git worktree add -b swarm/<run-id>/<node-id> ../<repo-name>-worktrees/<node-id> <base-branch>

# After the node commits and you review the diff:
git checkout <base-branch>
git merge --no-ff swarm/<run-id>/<node-id>

# After the merge. Skip this when the user wants the branch for review:
git worktree remove ../<repo-name>-worktrees/<node-id>
git branch -d swarm/<run-id>/<node-id>
```

Stop before `git worktree remove --force` or `git branch -D`. Ask the user
first.
An uncommitted change or an unmerged branch means work is at risk.
