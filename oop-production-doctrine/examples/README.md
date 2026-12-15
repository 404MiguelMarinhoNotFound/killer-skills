# Runnable examples

Every file here runs standalone on Python 3.10+ with **no dependencies**:

```bash
python examples/01_composition_over_inheritance.py
```

Verify them all:

```bash
python examples/run_all.py
```

`run_all.py` checks each example runs (exit 0), prints something, and contains
at least one `assert`. It exits non-zero on failure, so it works unchanged in
CI or a pre-commit hook. The assertion count is the important one: an example
that only prints can break *loudly* but never *wrongly*, and a file once printed
a computed number that contradicted the point it was making while exiting 0.

Each file follows the same shape — the flawed version first, the corrected
version second, and a `main()` that *demonstrates the failure actually
happening* rather than asserting it in a comment. The printed output is the
lesson; read the source for the reasoning.

| File | Demonstrates | Reference |
|---|---|---|
| `00_solid_walkthrough.py` | all five SOLID letters on one ingestion pipeline | `references/00-solid-by-example.md` |
| `01_composition_over_inheritance.py` | one override, two parents, opposite miscounts — ports of Bloch Item 18 and Ramalho ch. 14 | `references/01-composition-over-inheritance.md` |
| `02_protocol_vs_abc.py` | structural vs nominal typing; `runtime_checkable` accepting a wrong signature | `references/02-protocol-vs-abc.md` |
| `03_dry_vs_srp.py` | shameless duplication, then the same code abstracted after two cases vs after three — port of the 99 Bottles ordering | `references/03-dry-vs-srp.md` |
| `04_liskov.py` | five substitution failures, starting with `datetime`/`date` in the stdlib | `references/04-liskov-in-practice.md` |
| `05_law_of_demeter.py` | why delegating getters make the coupling worse | `references/05-law-of-demeter.md` |
| `06_immutability.py` | one value object rebuilt v0→v4, each version forced by the previous one's failure — port of the Fluent Python ch. 11 progression | `references/06-immutability-value-objects.md` |
| `07_interface_segregation.py` | counting stub methods in fakes to find the split | `references/07-interface-segregation.md` |
| `08_data_pipeline_boundaries.py` | pure transforms plus injected I/O, testable with no cluster | `references/08-data-pipeline-boundaries.md` |

## The five outputs worth reading before writing any OO code

1. **`01`** — the same subclass counts 6 against one parent and 3 against the
   next release of it, and against a builtin `dict` the override is skipped
   entirely. *Nothing public changed* in any case. This is the coupling that
   inheritance hides and review never catches.
2. **`04`** — `earliest(date, datetime)` raises `TypeError` in the standard
   library. Substitution failures type-check.
3. **`06`** — `unsafe_hash=True` puts an object in a set, one field is mutated,
   and the set can no longer find an object it still contains. The entry is
   unreachable and will never be collected.
4. **`07`** — `MagicMock` auto-generates every method, so the design signal
   disappears. The stub-method pain was the feedback.
5. **`03`** — the same three loaders abstracted two ways: six parameters and
   four booleans when the shape was guessed from two cases, two parameters and
   zero booleans when it was read off three. No commit in either history was
   unreasonable.

## Using these as templates

The domains are deliberately close to real work — LLM clients, embedding
stores, ingestion pipelines, Spark tables — so the structures transfer by
substitution rather than by analogy. `08_data_pipeline_boundaries.py` ships a
30-line `DataFrame` stand-in so it runs without Spark; replacing it with
`pyspark.sql.DataFrame` requires no other change, which is itself the point the
file is making.
