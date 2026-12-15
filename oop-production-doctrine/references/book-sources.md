# Book sources, per chapter

`sources.md` indexes what the *prose* is grounded in — mostly PEPs, essays, and
issue threads. This file is narrower and has one job: for each chapter, name the
book whose worked example is better than the one currently in `examples/`, and
say where that book's code actually lives.

Inclusion rule, stricter than `sources.md`: the book must have a **published,
locatable code artefact** — an official repo, a per-listing link, or listings
reproduced verbatim somewhere durable. Books that only print snippets inline are
listed as *prose only* and should be mined for the argument, not the code.

Language caveat up front: the canonical demonstrations of composition, Liskov,
and immutability are in Java, and the canonical demonstration of the wrong
abstraction is in Ruby. Port them; do not paraphrase them. A port that keeps the
original's failure visible is worth more than an original Python example that
only asserts the failure in a comment.

## The five that carry most of the weight

If only a handful get read, these are the ones whose examples are strictly
better than what this doctrine currently ships:

1. **Effective Java 3e, Item 18** — `InstrumentedHashSet`. The definitive
   version of example `01`: `addAll` internally calls `add`, so the override
   double-counts. Bloch then shows the `ForwardingSet` wrapper that fixes it.
2. **Fluent Python 2e, ch. 14** — the same failure in Python, and worse:
   `dict.update` bypasses an overridden `__setitem__` entirely (`DoppelDict`,
   `AnswerDict`). This is example `01`'s exact lesson, in the stdlib.
3. **99 Bottles of OOP 2e** — now has a **Python** edition. The whole book is
   the argument of example `03`: shameless duplication first, abstraction only
   once the shape is known.
4. **Fluent Python 2e, ch. 11** — `Vector2d` earning `__eq__`, `__hash__`, and
   read-only properties step by step. Supersedes example `06`'s trap-listing.
5. **Architecture Patterns with Python** — the only book-grade Python source
   for the boundary argument in chapters `00` and `08`, and it is free online.

## Per chapter

### 00 — SOLID by example

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| Architecture Patterns with Python — Percival & Gregory | ch. 1–4, 13 | One domain carried across all five letters, with the tests that only the refactored version makes possible — the same structure `00_solid_walkthrough.py` attempts | **Cloned locally**, read-only, CC-BY-ND: `book-references/cosmicpython-code/` — see `book-references/INDEX.md` for the file-by-file map. Upstream: https://github.com/cosmicpython/code · free text at https://cosmicpython.com |
| Effective Python 3e — Slatkin | ch. 7, Items 48–57 | Runnable, self-contained Python per idea; Item 49 (polymorphism over `isinstance`) is a cleaner OCP demo than a registry | **Cloned locally**, read-only, unlicensed: `book-references/effectivepython/` — see `book-references/INDEX.md`. Upstream: https://github.com/bslatkin/effectivepython (one file per item) |
| Agile Software Development: Principles, Patterns, and Practices — R. C. Martin | ch. 8 (SRP), 9 (OCP), 10 (LSP), 11 (DIP), 12 (ISP) | The original essays, each with a worked example and a stated cost. Note the book orders DIP before ISP, against the acronym. *Prose + C++/Java listings, no repo* | — |
| Clean Architecture — R. C. Martin | ch. 7–11 | The modern restatement. Argument only, **no code** — do not mine for examples | — |

### 01 — Composition over inheritance

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| Effective Java 3e — Bloch | Item 18 | `InstrumentedHashSet` → `ForwardingSet`. The failure is arithmetic and undeniable: insert 3 elements, `getAddCount()` returns 6 | https://github.com/jbloch/effective-java-3e-source-code |
| Fluent Python 2e — Ramalho | ch. 14, "Subclassing Built-In Types Is Tricky" | `DoppelDict`/`AnswerDict` — CPython's C-level `dict` methods never call your override. Python-native and worse than the Java case | https://github.com/fluentpython/example-code-2e → `14-inheritance/` |
| POODR 2e — Metz | ch. 6 (inheritance), 7 (modules), 8 (composition) | The bicycle-parts progression: same requirement built three ways, with the cost of each spelled out. *Ruby* | https://github.com/skmetz/poodr2 |
| Design Patterns — GoF | ch. 1, "Inheritance vs. Composition" | The origin of the maxim, and the reason it is about implementation reuse specifically | — |

### 02 — Protocol vs ABC

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| Fluent Python 2e — Ramalho | ch. 13, "Interfaces, Protocols, and ABCs" | The Tombola progression: informal protocol → ABC → `Protocol`, each with the check it does and does not perform. `tombola_tests.rst` is a subclass-conformance harness worth copying wholesale | https://github.com/fluentpython/example-code-2e → `13-protocol-abc/` |
| Effective Python 3e — Slatkin | Items 48, 57 | When a plain function beats an interface, and when to inherit from `collections.abc` instead of writing your own | https://github.com/bslatkin/effectivepython |
| A Philosophy of Software Design 2e — Ousterhout | ch. 4, 6 | "Deep modules": the interface/implementation ratio as the thing to optimise, which is the real reason to prefer narrow protocols. *Prose, small inline listings* | — |

### 03 — DRY vs SRP

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| 99 Bottles of OOP 2e — Metz, Owen, Stoltzfus | ch. 1–3, and the refactoring chapters | The entire book is this chapter's argument. "Shameless green" first, then the flocking rules to find the abstraction the code is asking for. **Python edition exists**; listing numbers link to the repo | https://sandimetz.com/99bottles (one purchase covers Ruby/JS/PHP/Python; listings link to GitHub) |
| The Pragmatic Programmer, 20th Anniversary Ed. — Hunt & Thomas | Topic 9, "The Evils of Duplication" | The authors' own correction: DRY is about duplicated *knowledge*, not duplicated text. This is the tradeoff the chapter needs stated by its originators | — |
| Refactoring 2e — Fowler | Smells: Divergent Change, Shotgun Surgery; refactorings: Extract/Inline Function | The decision criterion in operational form — which smell you have tells you which direction to move | https://refactoring.com/catalog/ (JavaScript) |

### 04 — Liskov in practice

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| Effective Java 3e — Bloch | Item 10 (`equals` contract) | `Point`/`ColorPoint`: there is *no* way to extend an instantiable class with a value component and preserve symmetry and transitivity. A substitution failure you can run | https://github.com/jbloch/effective-java-3e-source-code |
| Program Development in Java — Liskov & Guttag | ch. 7, "Type Hierarchy" | Liskov's own formulation: the signature, methods, and properties rules. Cite this rather than the 1994 paper when you want something actionable | — |
| Fluent Python 2e — Ramalho | ch. 14 | The Python-side view, including why `bool`/`int` and `datetime`/`date` are the standard counterexamples | https://github.com/fluentpython/example-code-2e |

### 05 — Law of Demeter

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| A Philosophy of Software Design 2e — Ousterhout | ch. 7 ("Different Layer, Different Abstraction"), ch. 8 ("Pull Complexity Downward") | The strongest book-grade *nuance*: pass-through methods are their own smell, so obeying Demeter mechanically produces a different defect. Exactly the tension this chapter claims | — |
| GOOS — Freeman & Pryce | ch. 6 ("Object-Oriented Style"), ch. 20 ("Listening to the Tests") | "Tell, don't ask", and the diagnosis that awkward test setup *is* the Demeter violation reporting itself | https://github.com/sf105/goos-code (Java, Auction Sniper) |
| POODR 2e — Metz | ch. 4, "Creating Flexible Interfaces" | The train-wreck section, with the message-sequence diagrams that make the coupling visible. *Ruby* | https://github.com/skmetz/poodr2 |

For a step-by-step GOOS history rather than the final state, the community
re-creations commit per book page: https://github.com/skinny85/goos-book-code
and https://github.com/vobarian/growing-object-oriented-software.

### 06 — Immutability and value objects

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| Fluent Python 2e — Ramalho | ch. 11, "A Pythonic Object" | `Vector2d` built up to `__eq__` → `__hash__` → read-only properties, each step motivated by a failure. Directly replaces the trap-listing in example `06` | https://github.com/fluentpython/example-code-2e → `11-pythonic-obj/` |
| Effective Java 3e — Bloch | Item 17 ("Minimize mutability"), Item 11 (`hashCode`) | The five rules for an immutable class, and why "make everything final" is a default rather than a dogma | https://github.com/jbloch/effective-java-3e-source-code |
| Effective Python 3e — Slatkin | Items 51, 56 | `frozen=True` dataclasses as the Python-native answer, with the cases where it is the wrong call | https://github.com/bslatkin/effectivepython |
| Architecture Patterns with Python | ch. 1 | `OrderLine` as a value object next to `Batch` as an entity — the split, in Python, in a domain that isn't geometry | https://github.com/cosmicpython/code |
| Domain-Driven Design — Evans · Implementing DDD — Vernon | Evans ch. 5 · Vernon ch. 6 | Where the value/entity distinction comes from and when it earns its keep | Vernon: https://github.com/VaughnVernon/IDDD_Samples (Java) |

### 07 — Interface segregation

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| GOOS — Freeman & Pryce | ch. 6 ("Object-Oriented Style"), ch. 8 ("Only Mock Types That You Own"), ch. 20 ("Listening to the Tests") | Interfaces discovered from the caller's need, one role at a time, with the tests as the pressure that keeps them narrow. This closes the gap `sources.md` flags for this chapter | https://github.com/sf105/goos-code (Apache-2.0) |
| Working Effectively with Legacy Code — Feathers | ch. 10, and the Extract Interface / Adapt Parameter recipes | The remedial view: fat interfaces found *after* the fact, and the mechanical steps out. Where the stub-method count comes from | — |
| Agile SD: Principles, Patterns, and Practices — R. C. Martin | ch. 12 | The original ISP chapter, Xerox printer story, with C++ | — |
| Object Design — Wirfs-Brock & McKean | Role stereotypes | Vocabulary for *why* a fat interface is two roles — useful when naming the split | — |

### 08 — Data pipeline boundaries

Still the weakest chapter, and the search did not fix it. No book combines
rigorous OO tradeoff discussion with production Spark code. Closest available:

| Source | Where in it | What to steal | Code |
|---|---|---|---|
| Architecture Patterns with Python | ch. 2 (repository), 4 (service layer), 13 (DI) | The boundary argument itself, in Python. Substitute `DataFrame` for the ORM and the structure holds — which is the claim this chapter is making anyway | https://github.com/cosmicpython/code |
| High Performance Spark 2e — Karau, Polak & Warren | the testing and validation chapter | What is actually testable without a cluster, and where the seam has to go. *Scala-first* | https://github.com/high-performance-spark/high-performance-spark-examples · https://github.com/holdenk/spark-testing-base |
| Designing Data-Intensive Applications — Kleppmann | ch. 10–12 | Batch/stream boundary reasoning. **No OO code** — argument only | — |
| Fundamentals of Data Engineering — Reis & Housley | undercurrents chapters | Vocabulary and lifecycle framing. **No code** | — |

Non-book but code-grade and closer to the point than any of the above:
`pyspark.testing.assertDataFrameEqual` (Spark 3.5+) and `chispa` show what the
assertion side looks like once the transform is pure. Treat hexagonal-Spark
template repos as unverified prior art, not as sources.

### 09 — LLM failure modes

No book. The empirical sources in `sources.md` remain the only grounding, and
one of them is an unreviewed preprint. Leave as is rather than padding it.

## What this changed about the examples

Three examples were rewritten as acknowledged ports, because the book version
demonstrates the failure harder than the original did. All three are done.

- **`01_composition_over_inheritance.py`** — carries two ports side by side,
  because they fail in opposite directions: Bloch's parent self-calls and
  double-counts (6 for 3 insertions), CPython's `dict` never calls the override
  at all (1 write observed for 3 keys). The pair makes the real point, which is
  that the caller cannot tell which parent they have.
- **`06_immutability.py`** — follows the `Vector2d` progression from Fluent
  Python ch. 11: v0 has no `__eq__`, v1 gains it and silently loses hashability,
  v2 "fixes" that with `unsafe_hash=True` and puts an unreachable entry in a
  set, v3 freezes, v4 hits shallow freezing. Each version exists because the
  previous one failed, rather than because a rules list said so.
- **`03_dry_vs_srp.py`** — follows the 99 Bottles ordering: shameless green
  first, then the same duplication abstracted two ways. Guessed from two cases
  it needs six parameters and four booleans; read off three cases it needs two
  parameters and none. Both refactors preserve behaviour, which is what makes
  the comparison fair.

Two kept their original Python but now cite a book for reasoning they previously
asserted without support: `07` (GOOS ch. 6, 8, 20) and `05` (Ousterhout ch. 7,
pass-through methods). In both, the citation is inline in the body, not only in
the trailing section.

When porting, attribute in the module docstring — "port of Effective Java 3e
Item 18" — and keep the original's names where they are not misleading.
`InstrumentedSet` is a better teaching name than anything invented here.

Licences permit direct copying in four cases (Fluent Python is MIT; GOOS and
both Spark repos are Apache-2.0). The doctrine declines all four so that every
file in `examples/` is original. That is a policy choice, revisitable, not a
legal constraint — do not record it as one.
