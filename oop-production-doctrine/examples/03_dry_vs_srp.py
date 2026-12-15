"""When to abstract: shameless duplication first, abstraction once it is visible.

Run:  python 03_dry_vs_srp.py

Companion to references/03-dry-vs-srp.md.

Structured along the method in 99 Bottles of OOP 2e (Metz, Owen & Stoltzfus):
write "Shameless Green" -- the most duplicated code that is correct and obvious
-- and only then look for the abstraction, by comparing concrete cases rather
than guessing from two. The domain and the code here are ours; the ordering is
theirs, and the ordering is the whole point.

The three acts below start from the SAME shameless duplication and diverge:

  Act 2 abstracts after two cases. The abstraction is guessed, and every later
        caller pays for the guess with another boolean.
  Act 3 waits for the third case, then reads the abstraction off the code.
        It arrives smaller, and with no booleans at all.

Both are refactors of the same starting point. Only one of them is reversible.
"""

from __future__ import annotations

import inspect
from typing import Callable

Record = dict[str, object]
Step = Callable[[list[Record]], list[Record]]


def _read(source: str) -> list[Record]:
    return [{"id": 1, "amount": 10}, {"id": 1, "amount": 10}, {"id": 2, "amount": -5}]


# --- the genuinely shared units of knowledge, each named ------------------


def keep_valid(records: list[Record]) -> list[Record]:
    return [r for r in records if int(r["amount"]) > 0]


def deduplicate(records: list[Record]) -> list[Record]:
    seen: set[object] = set()
    out: list[Record] = []
    for record in records:
        if record["id"] not in seen:
            seen.add(record["id"])
            out.append(record)
    return out


def migrate_schema(records: list[Record]) -> list[Record]:
    return [r | {"schema": "legacy"} for r in records]


def tag_tenant(tenant: str) -> Step:
    def step(records: list[Record]) -> list[Record]:
        return [r | {"tenant": tenant} for r in records]
    return step


# ---------------------------------------------------------------------------
# ACT 1 -- Shameless Green. Duplicated on purpose, and not apologised for.
# ---------------------------------------------------------------------------


def load_stream_green(source: str, tenant: str) -> list[Record]:
    rows = _read(source)
    rows = keep_valid(rows)
    rows = deduplicate(rows)
    rows = tag_tenant(tenant)(rows)
    return rows


def load_batch_green(source: str) -> list[Record]:
    rows = _read(source)
    rows = migrate_schema(rows)
    rows = keep_valid(rows)
    return rows


def load_export_green(source: str, tenant: str) -> list[Record]:
    """The third case. It does NOT exist yet during Act 2 -- that is the point."""
    rows = _read(source)
    rows = keep_valid(rows)
    rows = tag_tenant(tenant)(rows)
    return rows


# ---------------------------------------------------------------------------
# ACT 2 -- abstract after two cases. The shape has to be guessed, and the guess
#          is "one procedure with switches".
# ---------------------------------------------------------------------------


def load_guessed(
    source: str,
    tenant: str | None = None,
    is_batch: bool = False,
    legacy_schema: bool = False,
    skip_validation: bool = False,
    dedupe: bool = True,
) -> list[Record]:
    """Nobody wrote this on purpose; it accreted one reasonable commit at a time.

    Commit 2 merged the two loaders with `is_batch`. Commits 3 to 5 each met a
    caller that almost fitted, and each added one more boolean rather than
    reopening the merge.
    """
    rows = _read(source)
    if is_batch or legacy_schema:
        rows = migrate_schema(rows)
    if not skip_validation:
        rows = keep_valid(rows)
    if dedupe and not is_batch:
        rows = deduplicate(rows)
    if tenant is not None and not legacy_schema:
        rows = tag_tenant(tenant)(rows)
    return rows


# ---------------------------------------------------------------------------
# ACT 3 -- wait for the third case, then apply the flocking rules:
#          find what is most alike, find the smallest difference, remove it.
#
#          Alike:      all three read, then apply steps in order.
#          Difference: WHICH steps, and in WHAT order.
#          Removal:    make the sequence of steps the parameter.
# ---------------------------------------------------------------------------


def run_pipeline(source: str, steps: list[Step]) -> list[Record]:
    """The entire abstraction. No flags, because there is nothing to select."""
    rows = _read(source)
    for step in steps:
        rows = step(rows)
    return rows


def load_stream(source: str, tenant: str) -> list[Record]:
    return run_pipeline(source, [keep_valid, deduplicate, tag_tenant(tenant)])


def load_batch(source: str) -> list[Record]:
    return run_pipeline(source, [migrate_schema, keep_valid])


def load_export(source: str, tenant: str) -> list[Record]:
    return run_pipeline(source, [keep_valid, tag_tenant(tenant)])


def _boolean_parameters(func: Callable) -> int:
    defaults = func.__defaults__ or ()
    return sum(1 for d in defaults if isinstance(d, bool))


def _source_lines(func: Callable) -> int:
    """Executable lines in the body, ignoring the docstring and blanks."""
    body = inspect.getsource(func).splitlines()
    body = body[1:]                                    # drop the def line
    in_doc = False
    count = 0
    for raw in body:
        line = raw.strip()
        if line.startswith(('"""', "'''")):
            in_doc = not (in_doc or line.count('"""') == 2 or line.count("'''") == 2)
            continue
        if in_doc or not line or line.startswith("#"):
            continue
        count += 1
    return count


def main() -> None:
    print("act 1 -- shameless green")
    print(f"  stream: {len(load_stream_green('s', 'acme'))} records")
    print(f"  batch:  {len(load_batch_green('s'))} records")
    print(f"  export: {len(load_export_green('s', 'acme'))} records")
    print("  duplicated, correct, and obvious. Nothing here needs defending yet.\n")

    print("act 2 -- abstracted after two cases")
    params = load_guessed.__code__.co_argcount
    bools = _boolean_parameters(load_guessed)
    print(f"  parameters:      {params}")
    print(f"  boolean flags:   {bools}")
    print(f"  configurations:  {2 ** bools} nominal, 3 used, the rest untested")
    print("  every flag selects between BEHAVIOURS rather than tuning one.")
    print("  that is the diagnostic: the abstraction was guessed, not found.\n")

    print("act 3 -- abstracted after three cases")
    print(f"  parameters:      {run_pipeline.__code__.co_argcount}")
    print(f"  boolean flags:   {_boolean_parameters(run_pipeline)}")
    print(f"  source lines:    {_source_lines(run_pipeline)} "
          f"(act 2 needs {_source_lines(load_guessed)})")
    print("  the third case made the shape visible: these are not one procedure")
    print("  with switches, they are three orderings of shared steps.\n")

    print("both refactors preserve behaviour")
    assert load_stream("s", "acme") == load_stream_green("s", "acme")
    assert load_batch("s") == load_batch_green("s")
    assert load_export("s", "acme") == load_export_green("s", "acme")
    assert load_stream("s", "acme") == load_guessed("s", tenant="acme")
    print("  all three loaders match shameless green, and match act 2's output")
    print("  where act 2 can express them at all.\n")

    print("the difference shows up on the NEXT caller")
    audit = run_pipeline("s", [migrate_schema, keep_valid, deduplicate])
    print(f"  new audit loader added: {len(audit)} records")
    print("  act 3 cost: one line, no signature changed, nothing retested.")
    print("  act 2 cost: a seventh parameter, doubling 16 configurations to 32.\n")

    print(
        "rule of three: two samples cannot reveal the axis of variation. "
        "Stay shameless until the third case tells you what varies."
    )


if __name__ == "__main__":
    main()
