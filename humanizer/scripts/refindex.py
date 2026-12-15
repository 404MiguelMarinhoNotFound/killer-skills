"""Reference corpus helpers: article files, the article marker, and the index parsers."""
import re
from dataclasses import dataclass
from pathlib import Path

MARKER = "<!-- article -->"
NON_ARTICLES = {"README.md", "INDEX.md", "kept-cases.md", "baselines.md"}
GENRES = (
    "technical-memo", "business-letter", "explanatory-journalism", "narrative-feature", "criticism",
    "opinion", "obituary", "personal-essay", "speech", "sales-copy", "service-journalism", "fiction", "none",
)


@dataclass(frozen=True)
class Entry:
    file: str
    genre: str
    best_passages: tuple[tuple[int, int], ...]


@dataclass(frozen=True)
class Card:
    slug: str
    primary: str | None
    also: tuple[str, ...]


def _blocks(text: str, part: str) -> dict[str, list[str]]:
    """Map each `### name` heading under `## part` to its body lines."""
    blocks: dict[str, list[str]] = {}
    current = None
    in_part = False
    for line in text.splitlines():
        if line.startswith("## "):
            in_part = line[3:].strip() == part
            current = None
        elif in_part and line.startswith("### "):
            current = line[4:].strip()
            blocks[current] = []
        elif in_part and current is not None:
            blocks[current].append(line)
    return blocks


def _field(lines: list[str], name: str) -> str | None:
    prefix = f"{name}:"
    return next((ln[len(prefix):].strip() for ln in lines if ln.startswith(prefix)), None)


def _paths(value: str | None) -> tuple[str, ...]:
    return tuple(re.findall(r"`([^`]+)`", value or ""))


CANDIDATE_SECTIONS = (1, 2, 3, 4, 5, 6, 7, 9, 11, 12, 13, 17, 23, 25)
_CASE_HEAD = re.compile(r"^\*\*(Kept|Default)\.\*\* `([^`]+)` line (\d+)$")


@dataclass(frozen=True)
class KeptCase:
    section: int
    kind: str
    file: str
    line: int
    quote: str
    reason: str


def load_kept_cases(path: Path) -> list[KeptCase]:
    cases = []
    section = 0
    lines = path.read_text(encoding="utf-8").splitlines()
    for i, line in enumerate(lines):
        if line.startswith("## §"):
            section = int(re.match(r"## §(\d+)", line).group(1))
        m = _CASE_HEAD.match(line)
        if m:
            quote = lines[i + 1].removeprefix("> ").strip()
            cases.append(KeptCase(section, m.group(1).lower(), m.group(2), int(m.group(3)), quote, lines[i + 2].strip()))
    return cases


def load_index(path: Path) -> tuple[dict[str, Entry], dict[str, Card]]:
    text = path.read_text(encoding="utf-8")
    cards = {}
    for slug, lines in _blocks(text, "Genre cards").items():
        primary = _paths(_field(lines, "Primary"))
        cards[slug] = Card(slug, primary[0] if primary else None, _paths(_field(lines, "Also")))
    entries = {}
    for file, lines in _blocks(text, "Articles").items():
        ranges = re.findall(r"(\d+)-(\d+)", _field(lines, "Best passages") or "")
        entries[file] = Entry(file, _field(lines, "Genre") or "", tuple((int(a), int(b)) for a, b in ranges))
    return entries, cards


def article_files(refs_dir: Path) -> list[Path]:
    return sorted(p for p in refs_dir.rglob("*.md") if p.name not in NON_ARTICLES)


def rel(path: Path, refs_dir: Path) -> str:
    return path.relative_to(refs_dir).as_posix()


def body(text: str) -> str:
    _, found, after = text.partition(MARKER)
    return after if found else text
