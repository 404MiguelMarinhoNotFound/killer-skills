# Swarm run: fixture-good

## Goal

Validate the dag parser.

## Base

main

## Graph

```mermaid
graph TD
  A[node-a: first] --> C[node-c: last]
  B[node-b: second] --> C
```

## Nodes

| id | goal | depends_on | subagent_type | model | scope | worktree | status |
|---|---|---|---|---|---|---|---|
| node-a | first | — | generalPurpose | composer-2.5 | src/a | none | pending |
| node-b | second | — | explore | omit | read-only | none | pending |
| node-c | last | node-a, node-b | generalPurpose | cursor-grok-4.6-xhigh | src/c | none | pending |
