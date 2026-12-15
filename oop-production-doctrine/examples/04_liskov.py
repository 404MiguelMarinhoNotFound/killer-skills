"""Liskov violations that type-check and then break at runtime.

Run:  python 04_liskov.py

Companion to references/04-liskov-in-practice.md.

Every violation below passes a type checker. That is the whole problem: LSP
failures are invisible until a caller substitutes the subtype in production.
The first one is not invented -- it is in the Python standard library.
"""

from __future__ import annotations

import datetime
from dataclasses import dataclass
from typing import Protocol


@dataclass(frozen=True)
class Record:
    key: str
    value: str


# ---------------------------------------------------------------------------
# 1. THE REAL ONE: datetime is not substitutable for date.
# ---------------------------------------------------------------------------


def earliest(a: datetime.date, b: datetime.date) -> datetime.date:
    """Typed against `date`. A `datetime` is a `date` as far as mypy knows."""
    return a if a < b else b


# ---------------------------------------------------------------------------
# 2. Refusing part of the contract.
# ---------------------------------------------------------------------------


class Repository:
    def __init__(self) -> None:
        self._data: dict[str, Record] = {}

    def get(self, key: str) -> Record:
        return self._data[key]

    def save(self, record: Record) -> None:
        self._data[record.key] = record


class ReadOnlyRepository(Repository):
    """VIOLATION: an inherited method that refuses to work."""

    def save(self, record: Record) -> None:
        raise NotImplementedError("read-only")


def persist_all(repo: Repository, records: list[Record]) -> int:
    """Written against Repository. Has no reason to guard against save()."""
    for record in records:
        repo.save(record)
    return len(records)


# The fix: split the interface so the type system carries the truth.


class ReadableRepository(Protocol):
    def get(self, key: str) -> Record: ...


class WritableRepository(ReadableRepository, Protocol):
    def save(self, record: Record) -> None: ...


def persist_all_safe(repo: WritableRepository, records: list[Record]) -> int:
    for record in records:
        repo.save(record)
    return len(records)


class ReadOnlyStore:
    """Honest: satisfies ReadableRepository only. Cannot be passed to writers."""

    def __init__(self, data: dict[str, Record]) -> None:
        self._data = data

    def get(self, key: str) -> Record:
        return self._data[key]


# ---------------------------------------------------------------------------
# 3. Narrowing the return type.
# ---------------------------------------------------------------------------


class Search:
    def find(self, query: str) -> list[Record]:
        return [Record(query, "hit")]


class CachedSearch(Search):
    """VIOLATION: base promises a list; this returns None on a cache miss."""

    def __init__(self) -> None:
        self._cache: dict[str, list[Record]] = {}

    def find(self, query: str):          # noqa: ANN201 - deliberately wrong
        return self._cache.get(query)


def count_hits(search: Search, query: str) -> int:
    return len(search.find(query))       # crashes on the subclass


# ---------------------------------------------------------------------------
# 4. Strengthening a precondition.
# ---------------------------------------------------------------------------


class Normaliser:
    def normalise(self, text: str) -> str:
        return text.strip().lower()


class StrictNormaliser(Normaliser):
    """VIOLATION: base accepts any str; this demands a non-empty one."""

    def normalise(self, text: str) -> str:
        if not text:
            raise ValueError("text must not be empty")
        return text.strip().lower()


# ---------------------------------------------------------------------------
# 5. Adding an undocumented exception type.
# ---------------------------------------------------------------------------


class ConfigSource:
    """Contract: raises KeyError for a missing key. Nothing else."""

    def get(self, key: str) -> str:
        raise KeyError(key)


class RemoteConfigSource(ConfigSource):
    """VIOLATION: went over the network, so now it can also time out."""

    def get(self, key: str) -> str:
        raise TimeoutError("upstream unavailable")


def read_config(source: ConfigSource, key: str) -> str:
    try:
        return source.get(key)
    except KeyError:                      # the only documented failure
        return "default"


def main() -> None:
    print("1. stdlib: datetime vs date")
    d1, d2 = datetime.date(2026, 1, 1), datetime.date(2026, 6, 1)
    print(f"   date vs date -> {earliest(d1, d2)}")
    try:
        earliest(d1, datetime.datetime(2026, 6, 1))
    except TypeError as exc:
        print(f"   date vs datetime -> TypeError: {exc}")
        print("   type-checks fine; fails at runtime. Shipped, not invented.")

    print("\n2. subclass refusing the contract")
    assert persist_all(Repository(), [Record("a", "1")]) == 1
    try:
        persist_all(ReadOnlyRepository(), [Record("a", "1")])
    except NotImplementedError as exc:
        print(f"   caller written against the base exploded: {exc}")
    store = ReadOnlyStore({"a": Record("a", "1")})
    print(f"   split-interface version: ReadOnlyStore.get -> {store.get('a').value}")
    print("   ...and it simply cannot be passed to persist_all_safe")

    print("\n3. narrowed return type")
    print(f"   base:     {count_hits(Search(), 'x')} hits")
    try:
        count_hits(CachedSearch(), "x")
    except TypeError as exc:
        print(f"   subclass: TypeError: {exc}")

    print("\n4. strengthened precondition")
    print(f"   base on '': {Normaliser().normalise('')!r}")
    try:
        StrictNormaliser().normalise("")
    except ValueError as exc:
        print(f"   subclass on '': ValueError: {exc}")

    print("\n5. new exception type")
    print(f"   base: {read_config(ConfigSource(), 'k')}")
    try:
        read_config(RemoteConfigSource(), "k")
    except TimeoutError as exc:
        print(f"   subclass: uncaught TimeoutError: {exc}")

    print(
        "\ncheck before subclassing: can a caller who read ONLY the base's "
        "signature and docstring use this subclass and be right? "
        'If the answer needs "except when...", it is not a subtype.'
    )


if __name__ == "__main__":
    main()
