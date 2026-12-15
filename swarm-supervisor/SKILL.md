---
name: swarm-supervisor
description: Run one large parallel task as a Supervisor over a DAG of isolated Cursor subagents.
disable-model-invocation: true
---

# Swarm Supervisor

This skill is user-invoked.

Act as the **Supervisor** of a **DAG** (Directed Acyclic Graph). Split one large
task into nodes. Give each
node a contract. Dispatch each node to a Cursor subagent. Review each node before
you merge it.

Ground every action in the Cursor `Task` tool. `Task` gives you `subagent_type`,
`model`, `run_in_background`, `environment`, `resume`, and `interrupt`. Use no
other subagent mechanism. Do not invent tool behavior.

Two reference files hold the detail:

- [`model-routing.md`](model-routing.md) — subagent types, live model list,
  routing table, dispatch rules.
- [`dag-template.md`](dag-template.md) — run file template, node contract,
  worktree and branch commands.

## 1. Check the cost gate

A swarm costs more tokens and more wall-clock time than one agent.

- Small task, sequential task, or single-file task: do the work yourself. Stop
  this skill here.
- Large task with independent parts: continue. A direct user request for a swarm:
  continue.

Done when: you state `swarm` or `solo` in the chat.

## 2. Take the Supervisor role

Tell the user you act as the Supervisor. Pick a short run id, for example
`20260825-billing`.

You hold the plan and the chat history. Each subagent starts with an empty
context. A subagent reads only the prompt you write.

Done when: the chat names the Supervisor role and the run id.

## 3. Decompose into a DAG

Split the task by aspect. Do not split by sequential step. Use one node per
module, per domain, or per document set. Add an edge only for a real dependency.

Give every node five fields:

- `id` — short and stable.
- `goal` — one sentence.
- `output contract` — the exact artifact that proves the node is done.
- `depends_on` — the node ids whose output this node needs.
- `scope` — the files and folders the node may touch.

Write each node prompt as a self-contained brief. A node must not need context
that lives only in a sibling node or in your chat history. Two approaches satisfy
this rule:

- Add a parent node that produces the shared context as a file. Then quote that
  file in each child prompt.
- Copy a small, stable fact into every prompt that needs it. Use a naming rule or
  a file path.

Bound the recursion. A node runs no nested DAG. Cap the dispatch rounds for the
run, for example three rounds. Stop before you pass the cap.
Then report to the user.

Done when: every node holds the five fields, and no node prompt points at
sibling context.

## 4. Write the run file

Write the plan to `.cursor/tmp/swarm/<run-id>/dag.md` before you dispatch
anything. Copy the template from [`dag-template.md`](dag-template.md).

Then execute this script from the folder that holds this SKILL.md:

```text
python scripts/validate_dag.py <absolute-path-to-dag.md>
```

Stop if the exit code is not 0. Do not dispatch.

Show the user the Mermaid graph and the node table. Ask for a go-ahead when the
run touches shared paths, production paths, or protected branches.

Done when: the run file exists, the script prints `pass:`, and the chat shows
the graph and the node table.

## 5. Route each node

Match the subagent type and the model to the nature of the node. Read the
cost default and the routing table in [`model-routing.md`](model-routing.md)
first. Confirm each slug against the live `Task` tool schema in this session.

Write the live `Task` model list to a file. Use a JSON array of slugs, or one
slug per line. Then execute this script from the folder that holds this
SKILL.md:

```text
python scripts/check_models.py --live <live-list-file> --dag <absolute-path-to-dag.md>
```

Add `--user-model <slug>` when the user named a model.

Stop if the exit code is not 0. Copy the printed `light=` and `complex=` slugs
into the node table. Do not invent a slug.

Use the latest Composer slug for a light node. Use the latest Grok slug for a
complex node. Use a different model only when the user names it.

Done when: every node row holds a `subagent_type` and a model from the live
list, and the script prints `pass:`.

## 6. Isolate the writing nodes

Isolate every node whose writes can collide with another node's writes. Give it
one git worktree and one branch. `dag-template.md` holds the naming rule and the
commands.

- Branch from the branch its parent node used. Use the run base branch when the
  node has no parent. Confirm the base branch. Do not assume `main`.
- Create the worktree with `Shell` before you dispatch. State the absolute
  worktree path in the node prompt.
- A read-only node needs no worktree. Record that decision in the run file.

Git guardrails. Keep the user's history and branches safe:

- Ask the user before any `git reset --hard`, force-push, branch delete, or
  history rewrite.
- Merge into the node's parent branch by default. Ask the user before you merge
  into `main`, `master`, or the branch the user started on.
- Place worktrees in a sibling folder, for example
  `../<repo>-worktrees/<node-id>`. This keeps `git status` clean in the main
  tree.

Done when: every writing node holds a worktree path and a branch, or the run
file records why it needs none.

## 7. Dispatch the ready wave

Launch every node whose dependencies are satisfied. Put the parallel `Task`
calls in one message. Give each call:

- the self-contained prompt from step 3,
- the `subagent_type` and the model from step 5,
- the absolute worktree path and the branch from step 6,
- `run_in_background: true` for any non-trivial node.

Follow the dispatch rules in [`model-routing.md`](model-routing.md). They cover
Multitask Mode, `environment: "cloud"`, review subagents, and agent naming.

End the turn after the batch. The system sends a completion notice for each
subagent.

Done when: every ready node has one `Task` call, and you ended the turn.

## 8. Supervise on evidence

Supervise from artifacts. Read the node worktree diff, the node output files, and
the run file. Update the `status` column from this evidence.

Wait by ending the turn. The completion notice arrives on its own. Do not poll a
`Task` subagent with `AwaitShell`. Reserve `AwaitShell` for shell jobs.

Redirect a node only on hard evidence. Writes outside the declared scope count as
hard evidence. A clearly wrong direction counts as hard evidence. Then call
`resume` on the agent id with `interrupt: true`. Quote the node contract.

An interrupt discards in-flight work. Prefer a fix in the review step for
anything smaller.

Done when: every dispatched node holds a completion notice or a recorded
redirect.

## 9. Review before merge

Review each finished node against its contract:

1. Read the node diff against its base branch. Check the writes against the
   declared scope.
2. Dispatch a `bugbot` node for a non-trivial diff. Dispatch a
   `security-review` node for auth, secrets, permissions, or data handling.
3. Run the available tests and linters in the node worktree.
4. On a finding, `resume` the node agent with fix instructions. Mark the node
   `failed` when the work is not recoverable.

Done when: each node holds one recorded verdict: `pass`, `fix`, or `failed`.

## 10. Merge and clean up

Merge each `pass` branch into the branch it started from. Then remove the
worktree with `git worktree remove`. Delete the merged branch. Keep the branch
when the user asks to review it.

Done when: every `pass` node is merged into its base, and its worktree is removed
or kept on user request.

## 11. Advance the DAG, then verify the whole

Repeat steps 7 to 10 for each next wave. Run one integration pass after the last
merge. Use your own review, a `bugbot` node, or a `security-review` node. This
pass checks that the parts compose.

Done when: every node is `merged` or `failed`, and the integration pass holds a
recorded result.

## 12. Report

Report in short form. Do not repeat the whole DAG. Name these items:

- each node, with its subagent type and its model,
- each model substitution,
- each merge target,
- each redirect,
- each failed node and its blocked dependents,
- the integration result.

Done when: the report names all six items above.

## Partial failure

A node can fail after sibling nodes merge. Hold the merged work.

1. Stop the dependents of the failed node. Do not dispatch them.

   Done when: no dependent of the failed node is dispatched.

2. Keep every merged parent. A merged parent stays merged.

   Done when: every merged parent branch stays merged.

3. Report the failed node, its blocked dependents, and the merged state.

   Done when: the chat names the failed node, its blocked dependents, and the
   merged state.

4. Ask the user before you roll back any merge.

   Done when: the user approves or rejects each rollback before you run it.

5. Re-dispatch the failed contract to a fresh subagent on the user's go-ahead.

   Done when: a fresh subagent runs the failed contract after the user's
   go-ahead.

## Worked example

Task: "Add one billing field end to end. Update config parsing, align the
schema, apply the migration, and document it."

Run id: `20260825-billing`.

Wave 1 dispatches two nodes in one message. `node-config` writes `src/config/**`
with `generalPurpose` and `composer-2.5` in its own worktree. `node-schema` reads
the schema with `explore` and no worktree.

Wave 2 dispatches `node-migration`. It depends on both wave 1 nodes. It writes
`src/migrations/**` with `generalPurpose` and `cursor-grok-4.6-xhigh`. The
migration logic is complex.

Wave 3 dispatches `node-docs`. It writes `docs/**` with `generalPurpose` and
`composer-2.5`.

The Supervisor reviews each diff. The Supervisor merges each branch into its
parent branch. The Supervisor runs one integration pass over config, migration,
and docs.

## Related

- [`scripts/validate_dag.py`](scripts/validate_dag.py) — execute after you write
  `dag.md`. Do not read it as a substitute for a run.
- [`scripts/check_models.py`](scripts/check_models.py) — execute after you pick
  models. Pass the live list. Do not invent slugs.
- [`dag-template.md`](dag-template.md) — run file template, node contract,
  worktree and branch commands.
- [`model-routing.md`](model-routing.md) — subagent types, live model list,
  routing table, dispatch rules.
- `prompt-enrichment-workflow` — turn a vague prompt into an original file and an
  enriched file. Model-invoked. Run it before a swarm when the goal is unclear.
- `plan-to-onepager` — distill a plan or a report into one offline HTML file.
  Model-invoked. Run it after a swarm to brief a reader.
