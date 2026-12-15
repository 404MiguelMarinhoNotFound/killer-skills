# `typing.Protocol` vs `abc.ABC`

**Sources**
- PEP 544, *Protocols: Structural subtyping (static duck typing)* — https://peps.python.org/pep-0544/
- Python typing spec, *Protocols* — https://typing.python.org/en/latest/spec/protocol.html
- Justin A. Ellis, *Abstract Base Classes and Protocols* — https://jellis18.github.io/post/2022-01-11-abc-vs-protocol/

## The tradeoff

PEP 544 states it directly: the authors still slightly prefer nominal subtyping
over structural in the static typing world, and protocols are deliberately
shallow at runtime — protocol classes are simple ABCs, with no intent to provide
sophisticated runtime instance and class checks.

So the axis is **who owns the implementer**:

| | `Protocol` | `ABC` |
|---|---|---|
| Implementer must import your module | no | yes |
| Works for third-party / stdlib types | yes | only via `register()` |
| Enforced at | type-check time | instantiation time |
| Can share implementation code | no | yes (template method) |
| Missing method surfaces as | mypy error | `TypeError` on construction |
| Best for | boundaries you consume | hierarchies you own |

Rule of thumb: **Protocol for what you depend on, ABC for what you extend.**

## Protocol — for a dependency you do not own

The dependency-inversion case. The interface lives with the *consumer*, and
neither the vendor adapter nor the test fake needs to inherit anything.

```python
from typing import Protocol


class EmbeddingStore(Protocol):
    def upsert(self, doc_id: str, vector: list[float]) -> None: ...
    def search(self, vector: list[float], k: int) -> list[str]: ...


class RetrievalService:
    def __init__(self, store: EmbeddingStore) -> None:
        self._store = store

    def index(self, doc_id: str, vector: list[float]) -> None:
        self._store.upsert(doc_id, vector)
```

The fake is a plain class — no import of `EmbeddingStore`, no base class, no
mock library:

```python
class InMemoryStore:
    def __init__(self) -> None:
        self._vectors: dict[str, list[float]] = {}

    def upsert(self, doc_id: str, vector: list[float]) -> None:
        self._vectors[doc_id] = vector

    def search(self, vector: list[float], k: int) -> list[str]:
        return list(self._vectors)[:k]


def test_index_stores_document() -> None:
    store = InMemoryStore()
    RetrievalService(store).index("doc-1", [0.1, 0.2])
    assert store.search([0.1, 0.2], k=1) == ["doc-1"]
```

This is the whole payoff: the production class and the test double have no
common ancestor, so nothing forces them to move together.

## ABC — for a hierarchy you own and want enforced

Use an ABC when you need shared implementation, an enforced sequence, or a
construction-time guarantee.

```python
from abc import ABC, abstractmethod


class Evaluator(ABC):
    """We own every subclass. The base owns the invariant."""

    def evaluate(self, predictions: list[str], truth: list[str]) -> float:
        if len(predictions) != len(truth):
            raise ValueError("predictions and truth must align")
        return self._score(predictions, truth)

    @abstractmethod
    def _score(self, predictions: list[str], truth: list[str]) -> float: ...


class ExactMatch(Evaluator):
    def _score(self, predictions: list[str], truth: list[str]) -> float:
        hits = sum(p == t for p, t in zip(predictions, truth))
        return hits / len(truth)
```

Forgetting `_score` fails loudly and early:

```python
class Broken(Evaluator):
    pass


Broken()  # TypeError: Can't instantiate abstract class Broken
```

## `@runtime_checkable` and its limits

`isinstance` against a protocol checks **only that the attributes exist** — not
their signatures or types:

```python
from typing import Protocol, runtime_checkable


@runtime_checkable
class Closable(Protocol):
    def close(self) -> None: ...


class Wrong:
    def close(self, force: bool) -> None:  # incompatible signature
        ...


isinstance(Wrong(), Closable)  # True — the check does not catch this
```

Treat it as a coarse guard, never as validation. It is also slower than a
normal `isinstance` and cannot be used with `issubclass` for non-method members.

## Decision procedure

1. Do you need shared code or an enforced construction-time contract? → **ABC**.
2. Is the implementer third-party, or is the point to decouple from it? → **Protocol**.
3. Only one implementation and no test double? → **neither yet**. Use the
   concrete class and extract the interface when the second implementation
   arrives.

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| Fluent Python 2e — Ramalho | ch. 13, "Interfaces, Protocols, and ABCs" | The full progression: informal protocol → ABC → `Protocol`, with what each check does and does not catch. `tombola_runner.py` + `tombola_tests.rst` run one conformance suite against every implementation — the pattern worth stealing | `book-references/fluentpython/13-protocol-abc/` |
| Effective Python 3e — Slatkin | Item 48 (functions over classes for simple interfaces), Item 57 (inherit from `collections.abc`) | The two cases where the answer is "neither": a callable is enough, or the stdlib already defines the contract | `book-references/effectivepython/example_code/item_048.py`, `item_057.py` |
| A Philosophy of Software Design 2e — Ousterhout | ch. 4 ("Modules Should Be Deep"), ch. 6 ("General-Purpose Modules are Deeper") | Why narrow interfaces win — the interface-to-implementation ratio is the thing being optimised, not the count of declarations | Book only |
