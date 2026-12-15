# Swarm run: fixture-cycle

## Goal

This dag has a cycle.

## Base

main

## Graph

```mermaid
graph TD
  A[node-a] --> B[node-b]
  B --> A
```

## Nodes

| id | goal | depends_on | subagent_type | model | scope | worktree | status |
|---|---|---|---|---|---|---|---|
| node-a | first | node-b | generalPurpose | composer-2.5 | src/a | none | pending |
| node-b | second | node-a | generalPurpose | composer-2.5 | src/b | none | pending |
