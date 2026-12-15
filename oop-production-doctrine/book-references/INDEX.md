# Index of the local book-references clones

This folder is the skill's primary code reference for the SOLID chapter: two
repos cloned read-only, indexed below against `../references/00-solid-by-example.md`.
Descriptions only — no code from either repo is reproduced here or copied into
the skill's examples. See `../references/book-sources.md` for the full
per-chapter source list across all ten reference files; this file is scoped to
what's actually cloned on disk in `cosmicpython-code/` and `effectivepython/`.

`../SKILL.md` routes here whenever the task is "find the book-grade version of
this idea before writing or rewriting an example."

**Licenses, checked before cloning:**
- `cosmicpython-code/license.txt` → **CC-BY-ND**. No-derivatives. Read only;
  do not copy, adapt, or port any of this code into the skill.
- `effectivepython/` → no license file → default all-rights-reserved. Read
  only; same restriction.
- `fluentpython/LICENSE` → **MIT**. Copying with attribution *is* permitted
  here. The skill declines that grant **by policy, not by licence**: every file
  in `examples/` stays original so the skill carries no third-party licence
  header and needs no per-file provenance check if it is ever published.

So all three are read-only in practice, but for two different reasons. Do not
collapse them — the MIT one is a choice that can be revisited, the other two
are not.

## cosmicpython-code/src/allocation/ — Architecture Patterns with Python

An order-allocation service. Maps to SOLID letters as follows:

| File | What it is | SOLID relevance |
|---|---|---|
| `domain/model.py` | `Product`, `Batch`, `OrderLine` — the domain entities, with `Batch` comparison/hashing and `Product.allocate` raising domain events instead of returning them via side channel | **S**: pure domain logic, no I/O. Root example for reference `06` (value objects) too — `OrderLine` is a frozen dataclass, `Batch` is an entity with identity via `reference` |
| `domain/commands.py`, `domain/events.py` | Plain dataclasses for commands-in / events-out | **S**: separates "what the caller wants" from "what happened," so the service layer doesn't need conditionals on both |
| `service_layer/handlers.py` | One function per command/event, plus `EVENT_HANDLERS`/`COMMAND_HANDLERS` dicts | **O**: new command or event type is a new function + a dict entry, not an edit to a dispatcher's `if/elif` |
| `service_layer/unit_of_work.py` | `AbstractUnitOfWork` (ABC) + `SqlAlchemyUnitOfWork` | **D**: service layer depends on the abstract UoW, never on SQLAlchemy directly |
| `service_layer/messagebus.py` | `MessageBus.handle` — routes commands/events to registered handlers, collects new events mid-flight | **O** + **S**: the dispatch loop never changes when handlers are added |
| `adapters/repository.py` | `AbstractRepository` (ABC, template-method `add`/`get` calling `_add`/`_get`) + `SqlAlchemyRepository` | **D** and **L**: any repository implementation must honour the same contract; template method owns the "track what was seen" invariant |
| `adapters/orm.py` | SQLAlchemy `Table` definitions + `start_mappers()`, classical mapping (not declarative) | Why: keeps the domain model (`model.py`) free of any ORM base class or import — the mapping is bolted on from outside |
| `adapters/notifications.py` | `AbstractNotifications` (ABC) + `EmailNotifications` | **D** + **I**: one-method interface, easy to fake in tests |
| `bootstrap.py` | `bootstrap()` — builds the `MessageBus` with real or injected dependencies, `inject_dependencies` wires handlers to only the deps they declare by parameter name | **D**: the single place that knows about concrete adapters; everything else takes interfaces as constructor/parameter args |
| `views.py` | Read-only query function, bypasses the domain model entirely | Deliberately **not** routed through the aggregate — a read model is a different axis of change (CQRS-flavoured **S**) |
| `entrypoints/flask_app.py` | HTTP routes translating JSON to commands and calling `bus.handle` | The only layer that knows about Flask; thin by design |

Read in this order for the D chapter specifically: `domain/model.py` →
`service_layer/handlers.py` → `service_layer/unit_of_work.py` →
`bootstrap.py`. That's the same arc `00-solid-by-example.md` walks through in
miniature.

## effectivepython/example_code/ — Effective Python 3e (Slatkin)

Chapter 7, "Classes and Interfaces," items 48–57. One file per item, several
items also have a numbered `_example_NN.py` for a later variant discussed
mid-item.

| File | Item | Relevance |
|---|---|---|
| `item_048.py` | Accept functions instead of classes for simple interfaces | Counterpoint to over-applying **O**: some "interfaces" should just be a callable parameter, not a Protocol |
| `item_049.py` | Prefer OO polymorphism over `isinstance` checks | The direct source for reference `00`'s `ExtractorRegistry` — dispatch via method lookup, not a chain of `isinstance`/`elif` |
| `item_050.py` | `functools.singledispatch` instead of OO polymorphism | The named exception to Item 49 — when function-first dispatch is the better fit |
| `item_051.py` (+ `_example_04`, `_example_05`) | `dataclasses` for lightweight classes | Relevant to reference `06`; shows the progression from plain class to `@dataclass` |
| `item_052.py` | `@classmethod` polymorphism for generic construction | Relevant to reference `02` — alternate constructors without subclassing the caller's code |
| `item_053.py` | Initialize parent classes with `super()` | Background for reference `01` — why `super()` and not the base class name directly, in cooperative multiple inheritance |
| `item_054.py` | Composing functionality with mix-ins | Direct counterpoint to reference `01` — the one place multiple inheritance is idiomatic in Python, and its limits |
| `item_055.py` | Public attributes over private ones | Background for the Core rules' "encapsulation is a means, not the goal" |
| `item_056.py` (+ `_example_11`, `_example_12`) | `dataclasses(frozen=True)` for immutable objects | Direct source for reference `06`'s frozen-dataclass pattern |
| `item_057.py` | Inherit from `collections.abc` for custom containers | The correct-inheritance counterexample to reference `01` — this *is* a case where subclassing is the contract, not reuse |

## fluentpython/ — Fluent Python 2e (Ramalho)

Three chapters matter here. Directory names verified on disk: the repo README
writes the chapter-13 link as `13-protocl-abc`, but the actual directory is
spelled correctly. Trust this list, not the README.

### `11-pythonic-obj/` — ch. 11, "A Pythonic Object"

The `vector2d_v0.py` → `v3.py` progression is the spine of the chapter: the
same class rebuilt four times, each version adding one capability and paying
one cost. This is the build-up that `references/06-immutability-value-objects.md`
argues for.

| File | What it adds |
|---|---|
| `vector2d_v0.py` | the baseline object: `__iter__`, `__repr__`, `__eq__`, `__bytes__` |
| `vector2d_v1.py` | `frombytes` alternate constructor |
| `vector2d_v2.py` | `__format__` and a custom format spec |
| `vector2d_v3.py` | read-only properties plus `__hash__` — the hashability step |
| `vector2d_v3_prophash.py`, `vector2d_v3_slots.py` | variants: property-based hashing, `__slots__` |
| `private/` | `leakprivate.py`, `no_respect.py` — what name mangling does and does not protect |
| `mem_test.py`, `slots.rst` | the memory cost that justifies `__slots__` |

### `13-protocol-abc/` — ch. 13, "Interfaces, Protocols, and ABCs"

| File | What it is |
|---|---|
| `tombola.py` | the ABC |
| `tombolist.py`, `bingo.py`, `lotto.py`, `drum.py` | implementations, including a registered virtual subclass |
| `tombola_runner.py` + `tombola_tests.rst` | a conformance harness run against every implementation — the pattern worth stealing for `references/02-protocol-vs-abc.md` |
| `tombola_subhook.py` | `__subclasshook__`, structural checks on an ABC |
| `double/` | `double_object.py`, `double_protocol.py`, `double_sequence.py` — the same operation typed four ways, with tests |
| `typing/` | `randompick.py`, `vector2d_v4/v5` — Protocol definitions and their tests |
| `frenchdeck2.py` | inheriting from `collections.abc` rather than declaring a Protocol |

### `14-inheritance/` — ch. 14, "Inheritance: For Better or for Worse"

| File | What it is |
|---|---|
| `strkeydict_dictsub.py` | `StrKeyDict(dict)` — subclassing a builtin, the case where C-level methods bypass your override |
| `diamond.py`, `diamond2.py` | MRO and diamond inheritance |
| `uppermixin.py` | mix-in classes, the legitimate multiple-inheritance case |

Note: the book's `DoppelDict`/`AnswerDict` examples are **in the prose only** —
they are not files in this repo. `strkeydict_dictsub.py` is the repo's version
of the same lesson. Cite the book section for the concept, this file for code.

## Suggested next step

Both repos are read-only references. If you want any of these ideas in the
skill itself, the path is the same one used for `01_composition_over_inheritance.py`:
read the item/file above, then write an original Python example in
`oop-production-doctrine/examples/` that teaches the same lesson, with a
docstring crediting the item/chapter it's inspired by. Candidates that would
most improve the current examples, ranked:

1. `item_049.py` → tighten `00_solid_walkthrough.py`'s O section, which already
   does this but could cite it directly.
2. `item_054.py` (mix-ins) → strengthens reference `01`'s "legitimate
   inheritance" section with the mix-in case, which the doctrine doesn't cover
   yet.
3. `adapters/repository.py`'s template-method ABC → a second worked example
   for reference `02` (Protocol vs ABC), showing an ABC that's correct because
   the base class enforces a real invariant (`seen` tracking), not just because
   it declares methods.
