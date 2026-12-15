"""Composition over inheritance: the override you cannot reason about.

Run:  python 01_composition_over_inheritance.py

Companion to references/01-composition-over-inheritance.md.

Two ports, deliberately placed next to each other because they fail in OPPOSITE
directions from the same mistake:

  * Effective Java 3e, Item 18 (Bloch) -- `InstrumentedHashSet`. The parent's
    bulk method calls the overridden one, so the count is DOUBLE.
  * Fluent Python 2e, ch. 14 (Ramalho) -- subclassing `dict`. The parent's bulk
    method never calls the overridden one, so the count is ZERO.

Same override, same shape of subclass, opposite bugs. Neither behaviour is in
the documented contract of either parent, which is the whole point: from
outside the class there is no way to know which one you have.

Code written for this doctrine; the scenarios and the names are theirs.
"""

from __future__ import annotations

from abc import ABC, abstractmethod
from typing import Iterable, Protocol

# ---------------------------------------------------------------------------
# A collection we do not own. `add_all` calling `add` is an implementation
# detail -- it is nowhere in the docstring, because it is nobody's business.
# ---------------------------------------------------------------------------


class SimpleSet:
    def __init__(self) -> None:
        self._items: list[str] = []

    def add(self, item: str) -> bool:
        if item in self._items:
            return False
        self._items.append(item)
        return True

    def add_all(self, items: Iterable[str]) -> bool:
        changed = False
        for item in items:
            if self.add(item):        # self-call: the coupling, undocumented
                changed = True
        return changed

    def __len__(self) -> int:
        return len(self._items)


class SimpleSetV3(SimpleSet):
    """Next release. Public behaviour identical; `add_all` no longer self-calls.

    A reasonable optimisation. No signature changed, no documented behaviour
    changed, and the release notes say "performance improvements".
    """

    def add_all(self, items: Iterable[str]) -> bool:
        fresh = [i for i in items if i not in self._items]
        self._items.extend(fresh)
        return bool(fresh)


# ---------------------------------------------------------------------------
# BAD (Bloch, Item 18): instrument by subclassing.
# ---------------------------------------------------------------------------


class InstrumentedSet(SimpleSet):
    """Counts attempted insertions. Over-counts, and the author cannot see why."""

    def __init__(self) -> None:
        super().__init__()
        self.add_count = 0

    def add(self, item: str) -> bool:
        self.add_count += 1
        return super().add(item)

    def add_all(self, items: Iterable[str]) -> bool:
        items = list(items)
        self.add_count += len(items)
        return super().add_all(items)    # which loops back into self.add


class InstrumentedSetV3(SimpleSetV3):
    """Byte-for-byte the same subclass body, against the upgraded parent.

    Duplicated rather than derived so the diff is exactly one word -- the base
    class. Nothing the author of this class wrote has changed.
    """

    def __init__(self) -> None:
        super().__init__()
        self.add_count = 0

    def add(self, item: str) -> bool:
        self.add_count += 1
        return super().add(item)

    def add_all(self, items: Iterable[str]) -> bool:
        items = list(items)
        self.add_count += len(items)
        return super().add_all(items)


# ---------------------------------------------------------------------------
# BAD (Ramalho, ch. 14): the same mistake against a CPython builtin, where the
# override is not merely miscounted but never invoked at all.
# ---------------------------------------------------------------------------


class CountingDict(dict):
    """`dict.__init__` and `dict.update` are C code. They do not call this."""

    def __init__(self, *args, **kwargs) -> None:
        self.writes = 0
        super().__init__(*args, **kwargs)

    def __setitem__(self, key, value) -> None:
        self.writes += 1
        super().__setitem__(key, value)


# ---------------------------------------------------------------------------
# GOOD: composition and forwarding. Depends on the interface, never on which
# internal method happens to call which.
# ---------------------------------------------------------------------------


class SetLike(Protocol):
    """Our interface, in our vocabulary. Both parents already satisfy it."""

    def add(self, item: str) -> bool: ...
    def add_all(self, items: Iterable[str]) -> bool: ...
    def __len__(self) -> int: ...


class ForwardingSet:
    """Bloch's forwarding class: delegation and nothing else."""

    def __init__(self, inner: SetLike) -> None:
        self._inner = inner

    def add(self, item: str) -> bool:
        return self._inner.add(item)

    def add_all(self, items: Iterable[str]) -> bool:
        return self._inner.add_all(items)

    def __len__(self) -> int:
        return len(self._inner)


class CountingSet(ForwardingSet):
    """Wraps ANY SetLike. Immune to how the wrapped object is implemented."""

    def __init__(self, inner: SetLike) -> None:
        super().__init__(inner)
        self.add_count = 0

    def add(self, item: str) -> bool:
        self.add_count += 1
        return super().add(item)

    def add_all(self, items: Iterable[str]) -> bool:
        items = list(items)
        self.add_count += len(items)
        return super().add_all(items)


class LoggingSet(ForwardingSet):
    def __init__(self, inner: SetLike) -> None:
        super().__init__(inner)
        self.lines: list[str] = []

    def add(self, item: str) -> bool:
        self.lines.append(f"add({item})")
        return super().add(item)


# ---------------------------------------------------------------------------
# Legitimate inheritance: a base that owns invariants subclasses must not skip.
# ---------------------------------------------------------------------------


class Ingestor(ABC):
    """Template method. The base owns the SEQUENCE and the CHECK."""

    def run(self, source: str) -> int:
        records = self.extract(source)
        if not records:
            raise ValueError(f"no records in {source}")
        return self.load(records)

    @abstractmethod
    def extract(self, source: str) -> list[dict]: ...

    @abstractmethod
    def load(self, records: list[dict]) -> int: ...


class CsvIngestor(Ingestor):
    def extract(self, source: str) -> list[dict]:
        return [{"row": n} for n in range(3)] if source.endswith(".csv") else []

    def load(self, records: list[dict]) -> int:
        return len(records)


def main() -> None:
    three = ["a", "b", "c"]

    # --- Bloch: the parent self-calls, so the override runs twice -----------
    subclassed = InstrumentedSet()
    subclassed.add_all(three)
    print(
        f"subclass, parent v1: inserted {len(subclassed)}, "
        f"counted {subclassed.add_count}  <- double"
    )

    # --- Same subclass, optimised parent. Silently a DIFFERENT number. ------
    upgraded = InstrumentedSetV3()
    upgraded.add_all(three)
    print(
        f"subclass, parent v3: inserted {len(upgraded)}, "
        f"counted {upgraded.add_count}  <- the upgrade changed the answer"
    )

    # --- Ramalho: against a builtin the override is never called at all -----
    counting = CountingDict(a=1)
    counting["b"] = 2
    counting.update(c=3)
    print(
        f"dict subclass: {len(counting)} keys stored, "
        f"{counting.writes} write(s) observed  <- __init__ and update bypass it"
    )

    # --- Composition: same instrumentation, stable across both parents ------
    wrapped_v1 = CountingSet(SimpleSet())
    wrapped_v1.add_all(three)
    wrapped_v3 = CountingSet(SimpleSetV3())
    wrapped_v3.add_all(three)
    print(
        f"composition: counted {wrapped_v1.add_count} on v1 and "
        f"{wrapped_v3.add_count} on v3  <- the upgrade is invisible"
    )
    assert wrapped_v1.add_count == wrapped_v3.add_count == 3

    # --- Behaviours stack by nesting, not by class explosion ----------------
    logged = LoggingSet(SimpleSet())
    stacked = CountingSet(logged)
    stacked.add("x")
    stacked.add("y")
    print(
        f"stacked wrappers: counted {stacked.add_count}, logged {logged.lines} "
        "-- no CountingLoggingSet class was needed"
    )
    print("class count for N behaviours: composition N, inheritance 2^N")

    # --- Inheritance used correctly -----------------------------------------
    assert CsvIngestor().run("data.csv") == 3
    try:
        CsvIngestor().run("data.txt")
    except ValueError as exc:
        print(f"base class enforced its invariant: {exc}")

    class Incomplete(Ingestor):
        pass

    try:
        Incomplete()  # type: ignore[abstract]
    except TypeError as exc:
        print(f"ABC refused an incomplete subclass at construction: {exc}")


if __name__ == "__main__":
    main()
