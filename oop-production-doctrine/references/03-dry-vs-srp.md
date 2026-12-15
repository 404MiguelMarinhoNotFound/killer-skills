# DRY vs SRP — when not to deduplicate

**Sources**
- Sandi Metz, *The Wrong Abstraction* — https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction
- J.B. Rainsberger, *Clarifying the Rule of Three in Refactoring* — https://blog.jbrains.ca/permalink/clarifying-the-rule-of-three-in-refactoring/
- Rule of Three (Fowler, *Refactoring*, ch. 2, crediting Don Roberts) — https://en.wikipedia.org/wiki/Rule_of_three_(computer_programming)

## The tradeoff

Metz's argument, and the one that matters most for generated code: duplication
is far cheaper than the wrong abstraction. Duplication has a **linear,
visible** cost. A wrong abstraction has a **compounding, hidden** one, because
each maintainer feels obliged to preserve the existing abstraction and adds a
parameter or a conditional instead of undoing it.

The correction rule: **deduplicate knowledge, not text.** Two blocks that look
alike but change for different reasons are not duplication — they are
coincidence. Merging them creates a class with two owners, which is exactly the
Single Responsibility violation DRY was supposed to prevent.

## The failure mode: an abstraction accreting flags

Two loaders start out nearly identical, so they get merged:

```python
def load(source, *, is_batch=False, legacy_schema=False, skip_validation=False,
         dedupe=True, tenant=None):
    rows = read_batch(source) if is_batch else read_stream(source)
    if legacy_schema:
        rows = [migrate(r) for r in rows]
    if not skip_validation:
        rows = [r for r in rows if valid(r)]
    if dedupe and not is_batch:
        rows = deduplicate(rows)
    if tenant is not None and not legacy_schema:
        rows = [r | {"tenant": tenant} for r in rows]
    return rows
```

Every flag is a scar from a caller that *almost* fit. The signature now encodes
a truth table nobody can hold in their head, and no caller uses more than a
third of the body. This is the shape Metz describes: the abstraction was
created from surface similarity, then defended past the point where it earned
its place.

## The fix: re-inline, then re-abstract on real seams

Metz's prescription is to push the abstraction back into its callers and only
then look for the genuine shared concept.

```python
def load_stream(source: str, tenant: str) -> list[Record]:
    rows = read_stream(source)
    rows = [r for r in rows if valid(r)]
    rows = deduplicate(rows)
    return [r | {"tenant": tenant} for r in rows]


def load_legacy_batch(source: str) -> list[Record]:
    """Frozen: this path follows the vendor's retired schema and will be
    deleted when the 2024 backfill is decommissioned."""
    return [migrate(r) for r in read_batch(source)]
```

Now `valid`, `deduplicate` and `migrate` are the real shared units — small,
named pieces of *knowledge* — while the two orchestrations stay apart because
they change for different reasons and on different schedules.

## Rule of three

Fowler's heuristic, crediting Don Roberts: write it once; wince at the second
copy but write it anyway; refactor on the third. Two occurrences are not enough
evidence to know which parts vary.

Rainsberger's refinement is the useful part: the rule is not about counting, it
is about **waiting until you can see the axis of variation.** Abstracting on
two samples means guessing the axis; guessing wrong produces the flag soup
above.

## Test to apply before merging two blocks

Ask: *would a single change request ever require editing one of these and not
the other?*

- **No** → same knowledge, merge it.
- **Yes** → coincidence. Leave them apart, and leave a one-line comment saying
  why, so the next reader (or model) does not "helpfully" merge them.

## Signals that an abstraction has gone wrong

- Boolean parameters that select between behaviours rather than tune one.
- A parameter that is meaningful only when another parameter has a certain value.
- Callers passing `None` for half the arguments.
- The docstring needing to explain modes.

Any of these means the abstraction should be re-inlined before it grows further,
not patched with one more flag.

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| 99 Bottles of OOP 2e — Metz, Owen & Stoltzfus | ch. 1–3, then the refactoring chapters | The whole book is this chapter's argument: write "shameless green" duplication first, then let the flocking rules surface the abstraction the code is asking for. Available in a Python edition | No public repo — listings are tied to purchase, https://sandimetz.com/99bottles |
| The Pragmatic Programmer, 20th Anniversary Ed. — Hunt & Thomas | Topic 9, "The Evils of Duplication" | The authors' own correction: DRY is about duplicated *knowledge*, not duplicated text. This is the tradeoff above, stated by the people who coined the rule | Book only |
| Refactoring 2e — Fowler | Smells: Divergent Change, Shotgun Surgery. Refactorings: Extract Function, Inline Function | The decision criterion in operational form — which smell you have tells you which direction to move | https://refactoring.com/catalog/ (JavaScript) |

The primary source here is purchase-gated, so unlike the other chapters there is
no repository to read alongside. The methodology is public and widely described;
the listings are not.
