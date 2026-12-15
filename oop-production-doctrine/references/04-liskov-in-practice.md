# Liskov Substitution in practice

**Sources**
- Glyph Lefkowitz, typeshed issue #3805, *`datetime.datetime` is not Liskov-substitutable for `datetime.date`* — https://github.com/python/typeshed/issues/3805
- CPython issue #73064, *datetime should not be a subclass of date* (closed "not a bug") — https://github.com/python/cpython/issues/73064
- Guido van Rossum, PEP 285, *Adding a bool type* — https://peps.python.org/pep-0285/

## The rule, stated usefully

A subtype must be usable anywhere the base type is **without the caller
knowing**. Concretely, a subclass may not:

- strengthen preconditions (require more than the base did),
- weaken postconditions (return less, or something narrower),
- raise exception types the base contract never mentioned,
- turn an inherited method into a no-op or an error.

Violations are expensive precisely because they type-check. Nothing fails until
a caller passes the subtype at runtime.

## The real one, in the standard library

`datetime` inherits from `date`, so every type checker accepts a `datetime`
where a `date` is expected. It then fails at runtime:

```python
import datetime


def earliest(a: datetime.date, b: datetime.date) -> datetime.date:
    return a if a < b else b


earliest(datetime.date(2026, 1, 1), datetime.date(2026, 6, 1))  # fine

earliest(datetime.date(2026, 1, 1), datetime.datetime(2026, 6, 1))
# TypeError: can't compare datetime.datetime to datetime.date
```

The subtype is accepted statically and breaks the caller's expectation
dynamically. This is the canonical Python case, and it is worth preferring over
`Square`/`Rectangle` precisely because it is shipped, widely used, and was
adjudicated on the CPython tracker rather than invented for a tutorial.

`bool` subclassing `int` is the adjacent case. Note the framing honestly: PEP
285 argues the design *is* substitutable — code expecting an `int` can be given
a `bool` and behaves as `0` or `1`. The surprises people cite
(`sum([True, True]) == 2`, `isinstance(flag, int)` returning `True`) are the
reverse direction. Cite PEP 285 as design rationale, not as an admission of a
violation.

## The production shape: a subclass that refuses part of the contract

```python
class Repository:
    def get(self, key: str) -> Record: ...
    def save(self, record: Record) -> None: ...


class ReadOnlyRepository(Repository):
    def save(self, record: Record) -> None:
        raise NotImplementedError("read-only")   # violation
```

Every caller typed against `Repository` is now a landmine. The fix is to split
the hierarchy so the type system carries the truth:

```python
from typing import Protocol


class ReadableRepository(Protocol):
    def get(self, key: str) -> Record: ...


class WritableRepository(ReadableRepository, Protocol):
    def save(self, record: Record) -> None: ...
```

A function that only reads asks for `ReadableRepository`; the read-only
implementation satisfies it honestly and cannot be passed where writes happen.

## The quieter violations

**Narrowing a return value.** The base promises a list; the subclass returns
`None` when empty. Every caller's `for` loop breaks.

```python
class Search:
    def find(self, q: str) -> list[Record]:
        return self._query(q)


class CachedSearch(Search):
    def find(self, q: str) -> list[Record] | None:   # violation
        return self._cache.get(q)
```

**Adding a precondition.** The base accepts any string; the subclass requires a
non-empty one and raises `ValueError`. Callers written against the base have no
reason to guard.

**Adding an exception type.** The base documents `KeyError`; the subclass also
raises `TimeoutError` because it went over the network. Callers catch the
documented one and crash on the new one. If the subtype needs I/O, the base
contract must say so from the start — or it is not the same abstraction.

## Check before you subclass

For each inherited method, ask: *can a caller who has only read the base class's
signature and docstring use this subclass and be right?* If the answer requires
"well, except when…", it is not a subtype. Use composition (reference 01) or
split the interface (reference 07).

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| Program Development in Java — Liskov & Guttag | ch. 7, "Type Hierarchy"; §7.9 "The Meaning of Subtypes" | Liskov's own formulation — the signature rule, the methods rule, the properties rule. Cite this rather than the 1994 paper when you want something a reviewer can apply | Book only |
| Effective Java 3e — Bloch | Item 10, "Obey the general contract when overriding equals" | `Point`/`ColorPoint`: there is no way to extend an instantiable class with a value component and keep symmetry and transitivity. A substitution failure you can run | https://github.com/jbloch/effective-java-3e-source-code (Java, no licence file) |
| Fluent Python 2e — Ramalho | ch. 14 | The Python-side view of when subclassing breaks the contract rather than extending it | `book-references/fluentpython/14-inheritance/` |

The `datetime`/`date` case used in the body above is a standard-library
violation, not a book example — it is tracked in `sources.md` under the typeshed
and CPython issues.
