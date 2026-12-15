# Source index

Every claim in this doctrine traces to one of these. Inclusion rule: a source
must both explain the concept with a stated tradeoff *and* have locatable code
or be a primary specification. Blocked from this index by policy: Medium,
LinkedIn Pulse, GeeksforGeeks, dev.to, tutorial-mill listicles.

Books are indexed separately in `book-sources.md`, chapter by chapter, with the
location of each book's published code. Read that one when writing or rewriting
an example; read this one when checking a claim in the prose.

## Primary specifications

| Topic | Source | Where |
|---|---|---|
| Structural typing | PEP 544 — Levkivskyi, Lehtosalo, Langa | https://peps.python.org/pep-0544/ |
| Protocol semantics | Python typing spec | https://typing.python.org/en/latest/spec/protocol.html |
| Frozen / eq / hash rules | `dataclasses` docs | https://docs.python.org/3/library/dataclasses.html |
| `bool` ⊂ `int` rationale | PEP 285 — van Rossum | https://peps.python.org/pep-0285/ |

## Named-engineer sources

| Topic | Source | Where |
|---|---|---|
| Subclassing taxonomy, the write-vs-read tradeoff | Hynek Schlawack | https://hynek.me/articles/python-subclassing-redux/ |
| Same, conference form (slides + video) | Schlawack, EuroPython 2023 | https://speakerdeck.com/hynek/subclassing-composition-python-and-you |
| Composition in the stdlib `logging` module | Brandon Rhodes | https://python-patterns.guide/gang-of-four/composition-over-inheritance/ |
| The wrong abstraction | Sandi Metz | https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction |
| Rule of three, refined | J.B. Rainsberger | https://blog.jbrains.ca/permalink/clarifying-the-rule-of-three-in-refactoring/ |
| Demeter counterargument | Ted Kaminski | https://www.tedinski.com/2018/12/18/the-law-of-demeter.html |
| Demeter, second opinion | David Bryant Copeland | https://naildrivin5.com/blog/2020/01/22/law-of-demeter-creates-more-problems-than-it-solves.html |
| `datetime`/`date` substitution failure | Glyph Lefkowitz, typeshed #3805 | https://github.com/python/typeshed/issues/3805 |
| Value/object split, immutability design | attrs #3 and PR #60 | https://github.com/python-attrs/attrs/issues/3 · https://github.com/python-attrs/attrs/pull/60 |
| attrs rationale | Glyph Lefkowitz | https://blog.glyph.im/2016/08/attrs.html |

## Empirical

| Topic | Source | Where |
|---|---|---|
| Smell rates in LLM code | Paul, Zhu & Bayley | https://arxiv.org/abs/2510.03029 |
| Architectural decay at scale | *AI-Generated Smells* | https://arxiv.org/abs/2605.02741 |

## Corroborating

- CPython issue #73064, *datetime should not be a subclass of date* — closed
  "not a bug", so it establishes the complaint is recognised, not that the
  design is agreed wrong: https://github.com/python/cpython/issues/73064
- Architecture Patterns with Python (Percival & Gregory), free full text —
  strongest on encapsulation as invariant ownership, DIP against a real ORM,
  aggregates, and testing at the right abstraction level:
  https://cosmicpython.com/ · code at https://github.com/cosmicpython/code
  (per-chapter branches) · prose source at https://github.com/cosmicpython/book

## Known weaknesses

Stated plainly so the doctrine can be strengthened rather than trusted blindly.

- **Reference 07 (Interface Segregation).** Closed for the argument, open for
  the code. *Growing Object-Oriented Software, Guided by Tests* (ch. 6, 8, 20)
  grounds the roles-from-the-caller reasoning and is now cited inline in that
  file; their code is Java. The Python examples remain original to this
  doctrine, so the demonstration is ours even though the reasoning is not.
- **Reference 08 (data pipelines).** Still no qualifying source. Nothing
  combines rigorous tradeoff discussion with production-grade Spark/Databricks
  OOP code from an authoritative author; the nearest substitutes are listed in
  `book-sources.md`. The reference remains original guidance derived from the
  other principles.
- **The examples are original where books do better.** `01`, `03`, and `06`
  each have a stronger published demonstration (Bloch Item 18, 99 Bottles,
  Ramalho ch. 11). Until they are ported, those three examples are the weakest
  part of this skill.
- **Metz and Kaminski** argue in Ruby and language-neutral terms respectively;
  the Python examples here are ports, not their code.
- **arXiv:2605.02741** is a preprint. Confirm peer-review status before citing
  it as reviewed.
- **PEP 285** should be cited as design rationale, not as an admission that
  `bool`/`int` violates substitution — the PEP argues the design *is*
  substitutable in the direction it cares about.
