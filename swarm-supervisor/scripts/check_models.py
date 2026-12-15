#!/usr/bin/env python3
"""Resolve and check swarm model slugs against a live Task list."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

PURPOSE_TYPES = frozenset(
    {
        "explore",
        "shell",
        "cursor-guide",
        "ci-investigator",
        "bugbot",
        "security-review",
    }
)
EMPTY_MODEL = frozenset({"", "-", "—", "–", "omit", "inherit", "none"})
SEPARATOR_RE = re.compile(r"^[\s|:-]+$")


def fail(message: str) -> int:
    print(f"fail: {message}")
    return 1


def pass_ok(message: str) -> int:
    print(f"pass: {message}")
    return 0


def version_key(slug: str) -> tuple[tuple[int, ...], str]:
    nums = tuple(int(part) for part in re.findall(r"\d+", slug))
    return nums, slug


def parse_live_list(raw: str) -> list[str]:
    text = raw.strip()
    if not text:
        return []
    if text[0] in "[{":
        data = json.loads(text)
        if isinstance(data, list):
            return [str(item).strip() for item in data if str(item).strip()]
        if isinstance(data, dict):
            for key in ("models", "model", "slugs"):
                value = data.get(key)
                if isinstance(value, list):
                    return [str(item).strip() for item in value if str(item).strip()]
            return [str(key).strip() for key in data.keys() if str(key).strip()]
        raise ValueError("live list JSON must be an array or object")
    parts = re.split(r"[\s,·•|]+", text)
    slugs: list[str] = []
    for part in parts:
        slug = part.strip().strip("`")
        if slug:
            slugs.append(slug)
    return slugs


def latest_in_family(slugs: list[str], kind: str) -> str | None:
    if kind == "composer":
        family = [slug for slug in slugs if slug.startswith("composer-")]
    elif kind == "grok":
        family = [slug for slug in slugs if "grok" in slug.lower()]
    else:
        raise ValueError(kind)
    if not family:
        return None
    return max(family, key=version_key)


def split_row(line: str) -> list[str]:
    stripped = line.strip()
    if stripped.startswith("|"):
        stripped = stripped[1:]
    if stripped.endswith("|"):
        stripped = stripped[:-1]
    return [cell.strip() for cell in stripped.split("|")]


def normalize_header(name: str) -> str:
    return re.sub(r"\s+", "_", name.strip().lower())


def dag_model_rows(path: Path) -> list[tuple[str, str, str]]:
    text = path.read_text(encoding="utf-8")
    nodes_match = re.search(r"^##\s+Nodes\s*$", text, re.MULTILINE)
    if not nodes_match:
        raise ValueError("missing ## Nodes heading")
    rest = text[nodes_match.end() :]
    next_heading = re.search(r"^##\s+", rest, re.MULTILINE)
    block = rest[: next_heading.start()] if next_heading else rest
    table_lines = [
        line.strip() for line in block.splitlines() if line.strip().startswith("|")
    ]
    if len(table_lines) < 2:
        raise ValueError("Nodes table is missing")
    header = [normalize_header(name) for name in split_row(table_lines[0])]
    needed = ("id", "subagent_type", "model")
    for name in needed:
        if name not in header:
            raise ValueError(f"missing column: {name}")
    idx = {name: header.index(name) for name in needed}
    rows: list[tuple[str, str, str]] = []
    for line in table_lines[1:]:
        if SEPARATOR_RE.match(line.replace("|", "").strip()) or SEPARATOR_RE.match(
            line
        ):
            continue
        cells = split_row(line)
        if len(cells) <= max(idx.values()):
            continue
        rows.append(
            (
                cells[idx["id"]],
                cells[idx["subagent_type"]],
                cells[idx["model"]],
            )
        )
    return rows


def allowed_models(
    light: str, complex_slug: str, user_model: str | None
) -> set[str]:
    allowed = {light, complex_slug}
    if user_model:
        allowed.add(user_model)
    return allowed


def check_dag(
    path: Path, light: str, complex_slug: str, user_model: str | None
) -> list[str]:
    errors: list[str] = []
    allowed = allowed_models(light, complex_slug, user_model)
    for node_id, subagent, model in dag_model_rows(path):
        kind = subagent.strip()
        slug = model.strip()
        if kind in PURPOSE_TYPES:
            if slug.lower() not in EMPTY_MODEL and slug not in allowed:
                errors.append(f"{node_id} purpose-built model {slug}")
            continue
        if kind == "best-of-n-runner":
            if slug.lower() not in EMPTY_MODEL and slug not in allowed:
                errors.append(f"{node_id} model {slug} not in cost default")
            continue
        if slug.lower() in EMPTY_MODEL:
            errors.append(f"{node_id} missing model")
            continue
        if slug not in allowed:
            errors.append(f"{node_id} model {slug} not in cost default")
    return errors


def load_live(path: Path | None) -> list[str]:
    raw = sys.stdin.read() if path is None else path.read_text(encoding="utf-8")
    return parse_live_list(raw)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Resolve latest Composer and Grok slugs from a live list."
    )
    parser.add_argument(
        "--live",
        help="File with the live Task model list. Use - for stdin.",
    )
    parser.add_argument("--light", help="Proposed light-node slug to check.")
    parser.add_argument("--complex", help="Proposed complex-node slug to check.")
    parser.add_argument(
        "--user-model",
        help="User-named slug. Must exist on the live list.",
    )
    parser.add_argument("--dag", help="Optional dag.md to check model cells.")
    args = parser.parse_args(argv)

    live_path: Path | None
    if args.live in (None, "-"):
        if sys.stdin.isatty() and args.live is None:
            return fail("pass --live FILE or pipe the live list on stdin")
        live_path = None
    else:
        live_path = Path(args.live)
        if not live_path.is_file():
            return fail(f"live list not found: {live_path}")

    try:
        slugs = load_live(live_path)
    except (OSError, json.JSONDecodeError, ValueError) as exc:
        return fail(f"cannot parse live list: {exc}")

    if not slugs:
        return fail("live list is empty")

    light = latest_in_family(slugs, "composer")
    complex_slug = latest_in_family(slugs, "grok")
    if light is None:
        return fail("no composer-* slug on the live list")
    if complex_slug is None:
        return fail("no grok slug on the live list")

    if args.user_model:
        if args.user_model not in slugs:
            return fail(f"user-model {args.user_model} is not on the live list")

    if args.light and args.light != light:
        if not args.user_model or args.light != args.user_model:
            return fail(f"light {args.light} != latest {light}")
    if args.complex and args.complex != complex_slug:
        if not args.user_model or args.complex != args.user_model:
            return fail(f"complex {args.complex} != latest {complex_slug}")

    if args.dag:
        dag_path = Path(args.dag)
        if not dag_path.is_file():
            return fail(f"dag file not found: {dag_path}")
        try:
            dag_errors = check_dag(dag_path, light, complex_slug, args.user_model)
        except (OSError, ValueError) as exc:
            return fail(str(exc))
        if dag_errors:
            return fail("; ".join(dag_errors))

    return pass_ok(f"light={light} complex={complex_slug}")


if __name__ == "__main__":
    sys.exit(main())
