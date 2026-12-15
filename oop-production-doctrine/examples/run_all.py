"""Verify every example still runs, still prints, and still checks itself.

Run:  python run_all.py          (from this directory)
      python examples/run_all.py (from the skill root)

`README.md` claims every example runs standalone on Python 3.10+ and prints the
failure actually occurring. This file is what makes that claim true rather than
aspirational. Exit code is 0 when every example passes, 1 otherwise, so it can
be wired into CI or a pre-commit hook unchanged.

Three checks per example, in increasing order of what they can catch:

1. **Exit code 0.** Catches outright breakage — an example using a stdlib
   feature newer than the interpreter, for instance.
2. **Non-empty stdout.** An example that runs silently teaches nothing.
3. **At least one `assert`.** This one is the lesson from a real defect: an
   example once printed a computed number directly beneath the words "the
   diagnostic", and the number contradicted the point the file was making. It
   exited 0 with plenty of output, so checks 1 and 2 both passed. Only an
   assertion inside the example itself can catch a claim that is merely wrong,
   so a file with no assertions is reported as UNCHECKED rather than passing
   quietly.

Check 3 is a warning, not a failure — some examples legitimately demonstrate by
printing alone. It exists to make that a deliberate choice rather than drift.
"""

from __future__ import annotations

import ast
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

EXAMPLES_DIR = Path(__file__).resolve().parent
TIMEOUT_SECONDS = 60


@dataclass(frozen=True)
class Result:
    name: str
    exit_code: int
    stdout: str
    stderr: str
    assertions: int

    @property
    def ran(self) -> bool:
        return self.exit_code == 0

    @property
    def spoke(self) -> bool:
        return bool(self.stdout.strip())

    @property
    def passed(self) -> bool:
        return self.ran and self.spoke

    @property
    def status(self) -> str:
        if not self.ran:
            return "FAIL"
        if not self.spoke:
            return "SILENT"
        if self.assertions == 0:
            return "UNCHECKED"
        return "PASS"


def count_assertions(path: Path) -> int:
    """Assertions in the file, as a proxy for 'this example checks its claims'."""
    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except SyntaxError:
        return 0
    return sum(1 for node in ast.walk(tree) if isinstance(node, ast.Assert))


def run_example(path: Path) -> Result:
    try:
        proc = subprocess.run(
            [sys.executable, path.name],
            cwd=path.parent,
            capture_output=True,
            text=True,
            timeout=TIMEOUT_SECONDS,
        )
    except subprocess.TimeoutExpired:
        return Result(path.name, 124, "", f"timed out after {TIMEOUT_SECONDS}s", 0)
    return Result(
        name=path.name,
        exit_code=proc.returncode,
        stdout=proc.stdout,
        stderr=proc.stderr,
        assertions=count_assertions(path),
    )


def discover() -> list[Path]:
    """Numbered examples only, so this runner never tries to run itself."""
    return sorted(EXAMPLES_DIR.glob("[0-9][0-9]_*.py"))


def main() -> int:
    paths = discover()
    if not paths:
        print(f"no examples found in {EXAMPLES_DIR}")
        return 1

    results = [run_example(path) for path in paths]

    width = max(len(r.name) for r in results)
    for result in results:
        detail = f"{result.assertions} assertion(s)" if result.ran else "did not run"
        print(f"  {result.status:<9} {result.name:<{width}}  {detail}")

    failures = [r for r in results if not r.passed]
    unchecked = [r for r in results if r.passed and r.assertions == 0]

    for result in failures:
        print(f"\n--- {result.name} ---")
        print((result.stderr or result.stdout).rstrip() or "(no output)")

    print()
    if unchecked:
        names = ", ".join(r.name for r in unchecked)
        print(f"{len(unchecked)} example(s) assert nothing: {names}")
        print("  these can only break loudly, never wrongly. Add an assertion")
        print("  for whatever the printed output claims.")

    print(f"{len(results) - len(failures)}/{len(results)} examples passed")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
