---
name: oop-production-doctrine
description: Doctrine for writing production-ready object-oriented code, primarily in Python — SOLID applied with tradeoffs, composition over inheritance, Protocol vs ABC, when NOT to apply DRY, Liskov, immutability and value objects, interface segregation, and where the object model stops in data pipelines. Ships twelve reference files, nine runnable annotated code examples, and three book-companion repositories indexed against the references. Use this skill whenever writing, refactoring, or reviewing classes, interfaces, abstractions, or type hierarchies; whenever choosing between a subclass and a wrapper, an ABC and a Protocol, or deduplicating two similar code paths; whenever explaining or teaching an OOP concept and a worked example would help; and whenever asked to make code "production ready", "cleaner", "more maintainable", or "better designed" — even if the words OOP, SOLID, or design pattern are never used.
---

# Production OOP Doctrine

Most OOP guidance is a list of rules. Rules are the easy part — any model can
recite SOLID. What actually separates production code from tutorial code is
knowing **which rule loses** when two of them conflict, and knowing when
applying a principle costs more than violating it.

This doctrine is organised around those conflicts. Every reference file states
a tradeoff, not a commandment, and carries working Python.

## How to use this skill

1. Apply the **Core rules** below to every piece of OO code you write.
2. When you hit one of the decision points in the routing table, open that
   reference file before choosing. Do not guess — these are the exact points
   where plausible-looking code goes wrong.
3. Before returning code, run the **Pre-flight check**.

## Core rules

These apply always and rarely conflict with each other.

**Enforce invariants at construction.** An object must be impossible to build
in an invalid state. Validate in `__init__`/`__post_init__` and raise there, not
three layers downstream where the traceback means nothing. This is what
encapsulation is actually for — private attributes are a means, not the goal.

**Depend on abstractions you own.** High-level policy must not import a vendor
SDK directly. Define the interface in your module, in the vocabulary of your
domain, and let the adapter implement it. The test is: can this class be tested
without network, filesystem, or a Spark session? If not, the dependency is
inverted the wrong way.

**Inject dependencies explicitly.** Constructor parameters, not module-level
globals, not `os.environ` reads inside methods. Hidden dependencies are the
single largest cause of untestable production classes.

**One reason to change.** "Single responsibility" means one axis of change or
one stakeholder — not "small classes". A class edited by both the prompt format
and the retry policy has two owners and will break on both.

**Behaviour with the data it guards.** A class that only holds fields and is
manipulated entirely from outside is a record; use a dataclass and be honest
about it, rather than wrapping it in getters and calling it encapsulation.

**Not everything should be a class.** A stateless transformation is a function.
Reach for a class when there is state, configuration, a resource handle, or a
genuine need to swap implementations.

## Routing table — read the reference before deciding

Each row has a reference file (the reasoning) and a runnable example (the same
idea as working code that demonstrates the failure). Read the reference to
decide; read or run the example when you need to see the shape.

| You are about to… | Read | Run |
|---|---|---|
| apply SOLID to a real class, or split a class that does too much | `references/00-solid-by-example.md` | `examples/00_solid_walkthrough.py` |
| write `class Foo(SomethingElse)` | `references/01-composition-over-inheritance.md` | `examples/01_composition_over_inheritance.py` |
| define an interface / base class | `references/02-protocol-vs-abc.md` | `examples/02_protocol_vs_abc.py` |
| deduplicate two similar code paths | `references/03-dry-vs-srp.md` | `examples/03_dry_vs_srp.py` |
| add a subclass or override a method | `references/04-liskov-in-practice.md` | `examples/04_liskov.py` |
| write `a.b.c.d`, or pass a whole object "for convenience" | `references/05-law-of-demeter.md` | `examples/05_law_of_demeter.py` |
| model a value, DTO, config, or anything crossing a boundary | `references/06-immutability-value-objects.md` | `examples/06_immutability.py` |
| find yourself writing stub methods in a fake or mock | `references/07-interface-segregation.md` | `examples/07_interface_segregation.py` |
| design classes around Spark, dataframes, or ETL jobs | `references/08-data-pipeline-boundaries.md` | `examples/08_data_pipeline_boundaries.py` |
| review or self-review generated OO code | `references/09-llm-failure-modes.md` | — |
| cite or extend this doctrine | `references/sources.md` | — |
| write, rewrite, or port an example | `references/book-sources.md`, then `book-references/INDEX.md` | — |

`examples/README.md` indexes all of them. Every example runs standalone on
Python 3.10+ with no dependencies, and prints the failure actually occurring
rather than asserting it in a comment — when explaining one of these concepts,
prefer showing that output to restating the definition. `python
examples/run_all.py` verifies that claim and exits non-zero if any example
breaks; run it after editing an example.

Each reference file ends with a **Book sources** section naming the book that
grounds it and where that book's code lives. `references/book-sources.md` is the
same material organised by chapter, for when you want all ten at once.

`book-references/` holds three book-companion repos cloned locally, indexed
file-by-file in `book-references/INDEX.md`. All three are read-only **by
policy**: two are restrictively licensed (CC-BY-ND and unlicensed), and the
third is MIT, where the grant is declined deliberately so that every file in
`examples/` stays original. Port ideas into your own Python the way
`examples/01_composition_over_inheritance.py` and `06_immutability.py` do, and
credit the source in the docstring.

## Pre-flight check

Before returning object-oriented code, verify each of these. If any fails, fix
it rather than explaining it away.

- **Constructible only when valid.** Can a caller build this object in a broken
  state? If yes, move validation into the constructor.
- **Testable without I/O.** Can the core logic be exercised with no network,
  no disk, no Spark? If not, an unowned dependency is baked in.
- **No speculative abstraction.** Every interface has at least two real
  implementations, or one real plus a test fake that is genuinely needed.
  A Protocol with a single implementer and no test double is premature.
- **Inheritance justified.** Every `class X(Y)` is either implementing an
  interface or a true specialisation. Nothing inherits merely to reuse code.
- **Substitutable.** Every subclass honours the base contract — no new
  exceptions, no `NotImplementedError` on an inherited method, no narrowed
  return types.
- **No god class.** No class both makes decisions and performs I/O and formats
  output. This is the most common failure in generated code.
- **Duplication is deliberate.** Any two similar blocks left un-merged are left
  that way because they change for different reasons — and where it is not
  obvious, a one-line comment says so.
- **Mutability is deliberate.** Anything crossing a process, thread, or module
  boundary is frozen unless there is a stated reason not to be.

## Tone when applying this

State the tradeoff you took, briefly, when the choice was non-obvious — "kept
these two loaders separate; they look alike but the batch one is driven by the
vendor's schema and will diverge." One line. Do not lecture, and do not append
a summary of which SOLID letters were honoured.
