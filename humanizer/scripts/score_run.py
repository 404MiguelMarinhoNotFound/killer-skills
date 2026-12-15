"""Score one eval run directory against the frozen cases.

    python scripts/score_run.py evals/runs/<YYYY-MM-DD>-<variant> [--cases tests/fixtures/cases.json]

Each output file is `<case_id>.r<rep>.txt`, holding the subagent's returned text verbatim.
"""
import argparse
import json
import re
import statistics
import sys
from dataclasses import dataclass
from pathlib import Path

from refindex import load_index
from textnorm import normalize, shingles

ROOT = Path(__file__).resolve().parent.parent
REFS = ROOT / "references"
CASES = ROOT / "tests" / "fixtures" / "cases.json"
OUTPUT_NAME = re.compile(r"^(?P<case>.+)\.r(?P<rep>\d+)\.txt$")


@dataclass(frozen=True)
class CaseScore:
    case_id: str
    rep: int
    kept: float
    removed: float
    facts: float
    copied: bool


def _share(spans: list[str], test) -> float:
    return 1.0 if not spans else sum(1 for s in spans if test(normalize(s))) / len(spans)


def score_case(case: dict, output: str, reference_text: str, rep: int = 0) -> CaseScore:
    out = normalize(output)
    allowed = shingles(case["text"]) | shingles(case.get("sample") or "")
    copied = bool((shingles(output) & shingles(reference_text)) - allowed)
    return CaseScore(
        case_id=case["id"],
        rep=rep,
        kept=_share(case["must_keep"], lambda s: s in out),
        removed=_share(case["must_remove"], lambda s: s not in out),
        facts=_share(case["facts"], lambda s: s in out),
        copied=copied,
    )


def reference_text(case: dict, refs_dir: Path) -> str:
    """Text the output must not copy from: the genre's primary article, plus the source article for human cases.

    For ai and sample cases the source article supplied the facts, so plain wording converges on it; it is excluded.
    """
    _, cards = load_index(refs_dir / "INDEX.md")
    source = case["source"].split(":", 1)[0] if case.get("source") else None
    card = cards.get(case.get("genre") or "")
    files = []
    if card and card.primary and not (case["kind"] in ("ai", "sample") and card.primary == source):
        files.append(card.primary)
    if source and case["kind"] in ("kept", "default") and source not in files:
        files.append(source)
    return "\n".join((refs_dir / f).read_text(encoding="utf-8") for f in files)


def score_dir(run_dir: Path, cases_path: Path, refs_dir: Path) -> list[CaseScore]:
    cases = {c["id"]: c for c in json.loads(cases_path.read_text(encoding="utf-8"))}
    scores = []
    for path in sorted(run_dir.glob("*.txt")):
        m = OUTPUT_NAME.match(path.name)
        if not m or m["case"] not in cases:
            continue
        case = cases[m["case"]]
        scores.append(score_case(case, path.read_text(encoding="utf-8"), reference_text(case, refs_dir), int(m["rep"])))
    return scores


def summarize(scores: list[CaseScore]) -> dict[str, dict[str, float]]:
    by_case: dict[str, list[CaseScore]] = {}
    for s in scores:
        by_case.setdefault(s.case_id, []).append(s)
    return {
        cid: {
            "reps": len(ss),
            "kept": statistics.mean(s.kept for s in ss),
            "removed": statistics.mean(s.removed for s in ss),
            "facts": statistics.mean(s.facts for s in ss),
            "copied_any": int(any(s.copied for s in ss)),
            "reps_keeping": sum(1 for s in ss if s.kept == 1.0),
        }
        for cid, ss in sorted(by_case.items())
    }


def write_inputs(cases_path: Path, out_dir: Path) -> list[Path]:
    """Write each case's text (and sample) to its own file, so eval subagents never see the scoring spans."""
    out_dir.mkdir(parents=True, exist_ok=True)
    written = []
    for case in json.loads(cases_path.read_text(encoding="utf-8")):
        parts = [("", case["text"])] + ([(".sample", case["sample"])] if case.get("sample") else [])
        for suffix, text in parts:
            path = out_dir / f"{case['id']}{suffix}.txt"
            path.write_text(text, encoding="utf-8")
            written.append(path)
    return written


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="score_run.py")
    parser.add_argument("run_dir", type=Path, nargs="?")
    parser.add_argument("--cases", type=Path, default=CASES)
    parser.add_argument("--write-inputs", action="store_true")
    args = parser.parse_args(argv)
    if args.write_inputs:
        for path in write_inputs(args.cases, ROOT / "evals" / "inputs"):
            print(f"wrote {path}")
        return 0
    if args.run_dir is None:
        print(parser.format_usage().strip())
        return 2
    scores = score_dir(args.run_dir, args.cases, REFS)
    summary = summarize(scores)
    (args.run_dir / "summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    print("| Case | Reps | Kept | Removed | Facts | Copied | Reps keeping |")
    print("|---|---|---|---|---|---|---|")
    for cid, s in summary.items():
        print(f"| {cid} | {s['reps']} | {s['kept']:.2f} | {s['removed']:.2f} | {s['facts']:.2f} "
              f"| {s['copied_any']} | {s['reps_keeping']} |")
    return 0


if __name__ == "__main__":
    sys.exit(main())
