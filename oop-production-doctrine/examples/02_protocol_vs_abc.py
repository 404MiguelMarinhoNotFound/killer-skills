"""Protocol vs ABC: what each one actually enforces, and when.

Run:  python 02_protocol_vs_abc.py

Companion to references/02-protocol-vs-abc.md.

Key demonstrations:
  1. A Protocol lets a third-party class satisfy your interface with no import.
  2. An ABC refuses an incomplete subclass at CONSTRUCTION time.
  3. @runtime_checkable only checks that names exist -- not signatures.
"""

from __future__ import annotations

from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from typing import Protocol, runtime_checkable

# ---------------------------------------------------------------------------
# PROTOCOL: for dependencies you do not own.
# ---------------------------------------------------------------------------


class EmbeddingStore(Protocol):
    """Declared by the CONSUMER. Implementers never import this."""

    def upsert(self, doc_id: str, vector: list[float]) -> None: ...
    def search(self, vector: list[float], k: int) -> list[str]: ...


@dataclass
class RetrievalService:
    store: EmbeddingStore          # typed against the protocol

    def index(self, doc_id: str, vector: list[float]) -> None:
        self.store.upsert(doc_id, vector)

    def nearest(self, vector: list[float], k: int = 3) -> list[str]:
        return self.store.search(vector, k)


class ThirdPartyVectorDB:
    """Imagine this came from pip. It has never heard of EmbeddingStore.

    It satisfies the protocol STRUCTURALLY -- no base class, no registration.
    """

    def __init__(self) -> None:
        self._data: dict[str, list[float]] = {}

    def upsert(self, doc_id: str, vector: list[float]) -> None:
        self._data[doc_id] = vector

    def search(self, vector: list[float], k: int) -> list[str]:
        return list(self._data)[:k]


class InMemoryStore:
    """The test double. Also no inheritance -- five lines, no mock library."""

    def __init__(self) -> None:
        self.vectors: dict[str, list[float]] = {}

    def upsert(self, doc_id: str, vector: list[float]) -> None:
        self.vectors[doc_id] = vector

    def search(self, vector: list[float], k: int) -> list[str]:
        return list(self.vectors)[:k]


# ---------------------------------------------------------------------------
# ABC: for hierarchies you own and want enforced.
# ---------------------------------------------------------------------------


class Evaluator(ABC):
    """We own every subclass, so the base can own the invariant."""

    def evaluate(self, predictions: list[str], truth: list[str]) -> float:
        if len(predictions) != len(truth):
            raise ValueError("predictions and truth must align")
        if not truth:
            raise ValueError("cannot evaluate an empty set")
        return self._score(predictions, truth)

    @abstractmethod
    def _score(self, predictions: list[str], truth: list[str]) -> float: ...


class ExactMatch(Evaluator):
    def _score(self, predictions: list[str], truth: list[str]) -> float:
        return sum(p == t for p, t in zip(predictions, truth)) / len(truth)


class CaseInsensitiveMatch(Evaluator):
    def _score(self, predictions: list[str], truth: list[str]) -> float:
        hits = sum(p.lower() == t.lower() for p, t in zip(predictions, truth))
        return hits / len(truth)


class ForgotToImplement(Evaluator):
    """Not instantiable. The failure arrives at construction, not in prod."""


# ---------------------------------------------------------------------------
# The runtime_checkable trap.
# ---------------------------------------------------------------------------


@runtime_checkable
class Closable(Protocol):
    def close(self) -> None: ...


class WrongSignature:
    def close(self, force: bool) -> None:   # incompatible with the protocol
        ...


class NotClosableAtAll:
    def shutdown(self) -> None: ...


def main() -> None:
    # --- Protocol: same service, three unrelated implementations -----------
    for store in (ThirdPartyVectorDB(), InMemoryStore()):
        service = RetrievalService(store)
        service.index("doc-1", [0.1, 0.2])
        assert service.nearest([0.1, 0.2], k=1) == ["doc-1"]
    print("protocol satisfied structurally by two classes sharing no ancestor")

    fake = InMemoryStore()
    RetrievalService(fake).index("doc-2", [0.3])
    assert "doc-2" in fake.vectors
    print("test double needed no base class, no mock, no patching")

    # --- ABC: enforcement happens at construction --------------------------
    assert ExactMatch().evaluate(["a", "b"], ["a", "c"]) == 0.5
    assert CaseInsensitiveMatch().evaluate(["A"], ["a"]) == 1.0
    print("ABC subclasses share the base's validation for free")

    try:
        ForgotToImplement()  # type: ignore[abstract]
    except TypeError as exc:
        print(f"ABC blocked incomplete subclass: {exc}")

    try:
        ExactMatch().evaluate(["a"], [])
    except ValueError as exc:
        print(f"invariant lives in ONE place, not in each subclass: {exc}")

    # --- runtime_checkable is shallow --------------------------------------
    print(
        "isinstance(WrongSignature(), Closable) ->",
        isinstance(WrongSignature(), Closable),
        "  <-- True, despite an incompatible signature",
    )
    print(
        "isinstance(NotClosableAtAll(), Closable) ->",
        isinstance(NotClosableAtAll(), Closable),
    )
    print("runtime_checkable checks NAMES only. Never use it as validation.")

    # --- The decision, restated -------------------------------------------
    print(
        "\nrule: Protocol for what you DEPEND ON, ABC for what you EXTEND. "
        "One implementation and no test double -> neither yet."
    )


if __name__ == "__main__":
    main()
