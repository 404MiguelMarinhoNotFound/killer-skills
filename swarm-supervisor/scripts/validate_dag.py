#!/usr/bin/env python3
"""Validate a swarm run file. Exit 0 on pass. Exit 1 on fail."""

from __future__ import annotations

import argparse
import re
import sys
from collections import defaultdict, deque
from pathlib import Path

REQUIRED_HEADINGS = ("Goal", "Base", "Graph", "Nodes")
REQUIRED_COLUMNS = (
    "id",
    "goal",
    "depends_on",
    "subagent_type",
    "model",
    "scope",
    "worktree",
    "status",
)
EMPTY_DEP_TOKENS = frozenset({"", "-", "—", "–", "none", "omit"})
SEPARATOR_RE = re.compile(r"^[\s|:-]+$")
MERMAID_RE = re.compile(r"```mermaid\s*\n.*?\n```", re.DOTALL)


def fail(message: str) -> int:
    print(f"fail: {message}")
    return 1


def pass_ok(message: str) -> int:
    print(f"pass: {message}")
    return 0


def heading_titles(text: str) -> set[str]:
    titles: set[str] = set()
    for line in text.splitlines():
        match = re.match(r"^#{1,6}\s+(.+?)\s*$", line)
        if match:
            titles.add(match.group(1).strip())
    return titles


def parse_table_rows(text: str) -> tuple[list[str], list[list[str]]]:
    nodes_match = re.search(r"^##\s+Nodes\s*$", text, re.MULTILINE)
    if not nodes_match:
        raise ValueError("missing ## Nodes heading")
    rest = text[nodes_match.end() :]
    next_heading = re.search(r"^##\s+", rest, re.MULTILINE)
    block = rest[: next_heading.start()] if next_heading else rest
    table_lines = [
        line.strip()
        for line in block.splitlines()
        if line.strip().startswith("|")
    ]
    if len(table_lines) < 2:
        raise ValueError("Nodes table is missing")
    header = split_row(table_lines[0])
    rows: list[list[str]] = []
    for line in table_lines[1:]:
        if SEPARATOR_RE.match(line.replace("|", "").strip()) or SEPARATOR_RE.match(
            line
        ):
            continue
        cells = split_row(line)
        if cells:
            rows.append(cells)
    return header, rows


def split_row(line: str) -> list[str]:
    stripped = line.strip()
    if stripped.startswith("|"):
        stripped = stripped[1:]
    if stripped.endswith("|"):
        stripped = stripped[:-1]
    return [cell.strip() for cell in stripped.split("|")]


def normalize_header(name: str) -> str:
    return re.sub(r"\s+", "_", name.strip().lower())


def parse_depends(raw: str) -> list[str]:
    tokens: list[str] = []
    for part in raw.split(","):
        token = part.strip()
        if token.lower() in EMPTY_DEP_TOKENS:
            continue
        if token:
            tokens.append(token)
    return tokens


def has_cycle(edges: dict[str, list[str]], ids: list[str]) -> bool:
    incoming: dict[str, int] = {node_id: 0 for node_id in ids}
    for src, dests in edges.items():
        if src not in incoming:
            continue
        for dest in dests:
            if dest in incoming:
                incoming[dest] += 1
    queue = deque([node_id for node_id, count in incoming.items() if count == 0])
    seen = 0
    while queue:
        node_id = queue.popleft()
        seen += 1
        for dest in edges.get(node_id, []):
            if dest not in incoming:
                continue
            incoming[dest] -= 1
            if incoming[dest] == 0:
                queue.append(dest)
    return seen != len(ids)


def validate(path: Path) -> int:
    if not path.is_file():
        return fail(f"dag file not found: {path}")
    text = path.read_text(encoding="utf-8")
    errors: list[str] = []

    titles = heading_titles(text)
    missing_headings = [name for name in REQUIRED_HEADINGS if name not in titles]
    if missing_headings:
        errors.append("missing headings: " + ", ".join(missing_headings))

    if not MERMAID_RE.search(text):
        errors.append("missing mermaid fence")
    else:
        mermaid = MERMAID_RE.search(text)
        inner = mermaid.group(0)
        if len(inner.strip()) < 20:
            errors.append("empty mermaid fence")

    try:
        header, rows = parse_table_rows(text)
    except ValueError as exc:
        errors.append(str(exc))
        return fail("; ".join(errors))

    columns = [normalize_header(name) for name in header]
    missing_cols = [name for name in REQUIRED_COLUMNS if name not in columns]
    if missing_cols:
        errors.append("missing columns: " + ", ".join(missing_cols))
        return fail("; ".join(errors))

    index = {name: columns.index(name) for name in REQUIRED_COLUMNS}
    ids: list[str] = []
    seen: set[str] = set()
    edges: dict[str, list[str]] = defaultdict(list)
    known: set[str] = set()

    for row in rows:
        if len(row) < len(columns):
            errors.append(f"short table row: {row[0] if row else '?'}")
            continue
        node_id = row[index["id"]]
        if not node_id:
            errors.append("empty node id")
            continue
        if node_id in seen:
            errors.append(f"duplicate id: {node_id}")
        seen.add(node_id)
        ids.append(node_id)
        known.add(node_id)

    for row in rows:
        if len(row) < len(columns):
            continue
        node_id = row[index["id"]]
        deps = parse_depends(row[index["depends_on"]])
        for dep in deps:
            if dep not in known:
                errors.append(f"unknown depends_on {dep} on {node_id}")
            else:
                edges[dep].append(node_id)
            if dep == node_id:
                errors.append(f"self-dependency on {node_id}")

    if ids and has_cycle(edges, ids):
        errors.append("cycle in depends_on")

    if errors:
        return fail("; ".join(errors))
    return pass_ok(f"dag valid ({len(ids)} nodes)")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Validate a swarm dag.md run file."
    )
    parser.add_argument("dag", help="Path to dag.md")
    args = parser.parse_args(argv)
    return validate(Path(args.dag))


if __name__ == "__main__":
    sys.exit(main())
