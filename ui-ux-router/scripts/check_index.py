#!/usr/bin/env python3
"""Check that the UI-UX router still matches the UI-UX skills on disk.

Run it after every pull, and before committing a router edit:

    python ui-ux-router/scripts/check_index.py
    python ui-ux-router/scripts/check_index.py --skills-dir path/to/ui-ux --forbid acme

Errors (exit code 1):
  - a skill folder on disk has no entry in references/skill-index.md
  - an index entry names a folder that does not exist
  - an index entry's name differs from the skill's frontmatter name
  - a skill appears twice in the index
  - the totals in SKILL.md and the index, or a family count, are wrong
  - a --forbid word appears in the router (keeps it project-agnostic)
Warnings (exit code 0):
  - a skill-like name in backticks in SKILL.md or improve-sweep.md that is no skill or folder
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROUTER = Path(__file__).resolve().parent.parent
INDEX = ROUTER / "references" / "skill-index.md"

# Backticked hyphenated words in the router that are not skill names.
NOT_SKILLS = {
    "disable-model-invocation", "user-invocable", "allowed-tools", "prefers-reduced-motion",
    "will-change", "font-display", "touch-action", "overscroll-behavior", "scroll-behavior",
    "safe-area-inset", "env-safe-area", "text-wrap", "view-transition", "content-visibility",
    "use-client", "font-feature-settings", "tabular-nums", "aria-live", "aria-label",
    "text-muted-foreground", "bg-primary", "motion-react", "react-native",
    "design-ui", "meta-design-setup",  # named in a Patch note because they do not exist
    "aria-invalid", "data-icon", "data-invalid", "ease-in", "ease-out", "ease-in-out", "theme-color",
}


def frontmatter_name(skill_md: Path) -> str | None:
    text = skill_md.read_text(encoding="utf-8", errors="replace")
    m = re.match(r"^﻿?---\s*\n(.*?)\n---", text, re.S)
    if not m:
        return None
    n = re.search(r"^name:\s*['\"]?([^'\"\n]+?)['\"]?\s*$", m.group(1), re.M)
    return n.group(1).strip() if n else None


def skills_on_disk(skills_dir: Path) -> dict[str, str | None]:
    """folder name -> frontmatter name, for every folder holding a SKILL.md."""
    found: dict[str, str | None] = {}
    for skill_md in sorted(skills_dir.rglob("SKILL.md")):
        found[skill_md.parent.name] = frontmatter_name(skill_md)
    return found


def index_entries(text: str) -> list[tuple[str, str, int]]:
    """(name, folder, family number) for every entry: '### `name`' blocks and table rows."""
    entries: list[tuple[str, str, int]] = []
    family = 0
    heading: str | None = None
    for line in text.splitlines():
        fam = re.match(r"^## (\d+)\.", line)
        if fam:
            family, heading = int(fam.group(1)), None
            continue
        if line.startswith("## "):
            family, heading = 0, None
            continue
        h = re.match(r"^### `([^`]+)`", line)
        if h:
            heading = h.group(1)
            continue
        f = re.search(r"\*\*Folder:\*\*\s*`([^`]+)`", line)
        if f and heading:
            entries.append((heading, f.group(1), family))
            heading = None
            continue
        row = re.match(r"^\|\s*`([^`]+)`\s*\|\s*`([^`]+)`\s*\|", line)
        if row and family:
            entries.append((row.group(2), row.group(1), family))
    return entries


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--skills-dir", type=Path, default=ROUTER.parent / "ui-ux",
                    help="folder holding the UI-UX skills (default: ../ui-ux next to the router)")
    ap.add_argument("--forbid", action="append", default=[],
                    help="a word that must not appear in the router (repeatable, case-insensitive)")
    args = ap.parse_args()

    errors: list[str] = []
    warnings: list[str] = []

    if not args.skills_dir.is_dir():
        print(f"ERROR: skills folder not found: {args.skills_dir}")
        return 1

    disk = skills_on_disk(args.skills_dir)
    index_text = INDEX.read_text(encoding="utf-8")
    entries = index_entries(index_text)

    seen: dict[str, int] = {}
    for name, folder, _ in entries:
        seen[folder] = seen.get(folder, 0) + 1
        if folder not in disk:
            errors.append(f"index entry `{name}` names folder `{folder}`, which is not on disk")
        elif disk[folder] and disk[folder] != name:
            errors.append(f"index entry `{name}` (folder `{folder}`): the skill's frontmatter name is `{disk[folder]}`")
    for folder, count in seen.items():
        if count > 1:
            errors.append(f"folder `{folder}` has {count} index entries")
    for folder, name in disk.items():
        if folder not in seen:
            errors.append(f"skill `{name or folder}` (folder `{folder}`) has no index entry")

    total = len(disk)
    m = re.search(r"one entry per skill, (\d+) in total", index_text)
    if not m:
        errors.append("index: total line 'one entry per skill, N in total' not found")
    elif int(m.group(1)) != total:
        errors.append(f"index says {m.group(1)} skills in total; there are {total} on disk")

    skill_text = (ROUTER / "SKILL.md").read_text(encoding="utf-8")
    m = re.search(r"There are (\d+) UI-UX skills", skill_text)
    if not m:
        errors.append("SKILL.md: 'There are N UI-UX skills' not found")
    elif int(m.group(1)) != total:
        errors.append(f"SKILL.md says {m.group(1)} UI-UX skills; there are {total} on disk")

    per_family: dict[int, int] = {}
    for _, _, fam in entries:
        per_family[fam] = per_family.get(fam, 0) + 1
    for num, claimed in re.findall(r"^(\d+)\. \[[^\]]+\]\([^)]*\) \((\d+)", index_text, re.M):
        actual = per_family.get(int(num), 0)
        if int(claimed) != actual:
            errors.append(f"index family {num} claims {claimed} skills; it has {actual} entries")

    router_files = [ROUTER / "SKILL.md", *sorted((ROUTER / "references").rglob("*.md"))]
    for word in args.forbid:
        pattern = re.compile(re.escape(word), re.I)
        for path in router_files:
            for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                if pattern.search(line):
                    errors.append(f"forbidden word '{word}' in {path.relative_to(ROUTER)}:{lineno}")

    known = {n for n in disk.values() if n} | set(disk) | {n for n, _, _ in entries}
    # Only the files that route (SKILL.md, the sweep) are scanned for names: the index
    # and conflicts are full of CSS and package names in backticks.
    for path in [ROUTER / "SKILL.md", ROUTER / "references" / "improve-sweep.md"]:
        if not path.exists():
            continue
        for token in sorted(set(re.findall(r"`([a-z0-9]+(?:-[a-z0-9]+)+)`", path.read_text(encoding="utf-8")))):
            if token not in known and token not in NOT_SKILLS and not token.startswith(("gsap-", "ui-ux-")):
                warnings.append(f"{path.relative_to(ROUTER)}: `{token}` is not a known skill name")
            elif token.startswith(("gsap-", "ui-ux-")) and token not in known:
                warnings.append(f"{path.relative_to(ROUTER)}: `{token}` looks like a skill but none has that name")

    for w in warnings:
        print(f"WARNING: {w}")
    for e in errors:
        print(f"ERROR: {e}")
    print(f"{total} skills on disk, {len(entries)} index entries, {len(errors)} errors, {len(warnings)} warnings")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
