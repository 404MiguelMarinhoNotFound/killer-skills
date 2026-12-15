import hashlib
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL = ROOT / "SKILL.md"
REFS = ROOT / "references"
VARIANT_V310 = ROOT / "evals" / "variants" / "skill-v3.1.0.md"
RESULTS = ROOT / "evals" / "results.md"


def skill_text(path: Path = SKILL) -> str:
    return path.read_text(encoding="utf-8")


def frontmatter(text: str) -> dict[str, str]:
    _, fm, _ = text.split("---", 2)
    meta: dict[str, str] = {}
    lines = fm.strip("\n").splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        key, _, value = line.partition(":")
        key, value = key.strip(), value.strip()
        if key == "description" and value == "|":
            block = []
            i += 1
            while i < len(lines) and (lines[i].startswith(" ") or not lines[i].strip()):
                block.append(lines[i].strip())
                i += 1
            meta["description"] = " ".join(b for b in block if b)
            continue
        if key == "version":
            meta["version"] = value.strip('"')
        elif key and not line.startswith(" "):
            meta[key] = value
        i += 1
    return meta


def section(text: str, n: int) -> str:
    lines = text.splitlines()
    start = next(i for i, ln in enumerate(lines) if ln.startswith(f"### {n}. "))
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith(("### ", "## "))), len(lines))
    return "\n".join(lines[start:end])


def between(text: str, start: str, end: str) -> str:
    a = text.index(start)
    return text[a:text.index(end, a)]


def voice_first_paragraph(text: str) -> str:
    after = text[text.index("### Voice") + len("### Voice"):]
    return after.strip().split("\n\n", 1)[0]


def body_words(text: str) -> int:
    return len(text.split())


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()


def keep_sections() -> tuple[int, ...]:
    m = re.search(r"^KEEP_SECTIONS:\s*(.+)$", RESULTS.read_text(encoding="utf-8"), re.M)
    value = m.group(1).strip()
    if value == "none":
        return ()
    return tuple(int(x) for x in value.split(","))
