# Composition over Inheritance

**Sources**
- Hynek Schlawack, *Subclassing in Python Redux* — https://hynek.me/articles/python-subclassing-redux/
- Hynek Schlawack, *Subclassing, Composition, Python, and You* (EuroPython 2023) — https://speakerdeck.com/hynek/subclassing-composition-python-and-you
- Brandon Rhodes, *The Composition Over Inheritance Principle* — https://python-patterns.guide/gang-of-four/composition-over-inheritance/

## The tradeoff

Inheritance is not free reuse. It couples the subclass to the parent's
*internals*, not just its public interface: a parent that starts calling its own
method internally can break every subclass that overrode it, without any
signature changing. Schlawack's framing is that you trade **writing
convenience for reading convenience** — subclassing is fast to write and slow to
understand, because behaviour is assembled across files at runtime.

Three kinds of subclassing, and only two are defensible:

| Kind | Verdict |
|---|---|
| Subclassing for **code reuse** | Almost never. Use composition. |
| Subclassing to **implement an interface** | Fine, but a `Protocol` is usually better (see reference 02). |
| Subclassing for **specialisation** — a true is-a with a stable contract | Legitimate. Must satisfy Liskov (reference 04). |

The failure mode Rhodes documents in the standard library is **subclass
explosion**: every new orthogonal behaviour multiplies the class count, because
each combination needs its own class.

## Bad: subclassing a vendor client for reuse

```python
from anthropic import Anthropic


class RetryingClient(Anthropic):
    """Inherits everything, including things we never meant to expose."""

    def messages_create(self, **kwargs):
        for attempt in range(3):
            try:
                return self.messages.create(**kwargs)
            except Exception:
                if attempt == 2:
                    raise
        raise AssertionError("unreachable")
```

Three problems, all invisible until they bite:

1. Every public attribute of the vendor SDK is now part of *your* class's API.
   You cannot change vendors without breaking callers.
2. An SDK upgrade that renames or reroutes an internal method changes your
   behaviour silently.
3. Adding caching and metrics means `CachingRetryingClient`,
   `MetricsRetryingClient`, `CachingMetricsRetryingClient` — subclass explosion.

## Good: composition against an interface you own

```python
from dataclasses import dataclass
from typing import Protocol


class LLMClient(Protocol):
    """The interface *we* need, in our vocabulary — not the vendor's."""

    def complete(self, prompt: str) -> str: ...


@dataclass(frozen=True)
class AnthropicClient:
    """Adapter. The only file that imports the vendor SDK."""

    _sdk: object

    def complete(self, prompt: str) -> str:
        response = self._sdk.messages.create(
            model="claude-sonnet-4-6",
            max_tokens=1024,
            messages=[{"role": "user", "content": prompt}],
        )
        return response.content[0].text


@dataclass(frozen=True)
class Retrying:
    """Wraps *any* LLMClient. Composes with any other wrapper."""

    inner: LLMClient
    attempts: int = 3

    def complete(self, prompt: str) -> str:
        last: Exception | None = None
        for _ in range(self.attempts):
            try:
                return self.inner.complete(prompt)
            except TransientError as exc:
                last = exc
        raise last  # type: ignore[misc]


@dataclass(frozen=True)
class Caching:
    inner: LLMClient
    cache: dict[str, str]

    def complete(self, prompt: str) -> str:
        if prompt not in self.cache:
            self.cache[prompt] = self.inner.complete(prompt)
        return self.cache[prompt]
```

Behaviours now combine by nesting rather than by multiplying classes:

```python
client = Caching(Retrying(AnthropicClient(sdk), attempts=5), cache={})
```

Each wrapper is independently testable with a two-line fake, and swapping the
vendor touches exactly one class.

## When inheritance is still right

A genuine specialisation with a stable contract and shared invariants — the
classic case being an abstract base you own that defines a template method:

```python
from abc import ABC, abstractmethod


class Ingestor(ABC):
    """Owns the sequence and the invariants; subclasses fill in one step."""

    def run(self, source: str) -> int:
        records = self.extract(source)
        if not records:
            raise EmptySourceError(source)
        return self.load(records)

    @abstractmethod
    def extract(self, source: str) -> list[dict]: ...

    @abstractmethod
    def load(self, records: list[dict]) -> int: ...
```

This is defensible because the base class owns behaviour the subclass must not
reimplement, and the contract is enforced rather than assumed.

## Delegation escape hatch — use sparingly

`__getattr__` forwarding gives inheritance-like convenience without the
coupling, at the cost of static analysis:

```python
class Instrumented:
    def __init__(self, inner: object) -> None:
        self._inner = inner

    def __getattr__(self, name: str):
        return getattr(self._inner, name)
```

Type checkers cannot see through this, so prefer explicit delegation of the two
or three methods you actually need.

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| Effective Java 3e — Bloch | Item 18, "Favor composition over inheritance" | `InstrumentedHashSet` double-counting because `addAll` calls `add`, and the `ForwardingSet` wrapper that fixes it. The canonical statement of this chapter's argument | https://github.com/jbloch/effective-java-3e-source-code (Java, no licence file) |
| Fluent Python 2e — Ramalho | ch. 14, "Subclassing Built-In Types Is Tricky" | The opposite failure: CPython's C-level `dict` methods never call your override. `DoppelDict`/`AnswerDict` are prose-only; the repo file is `strkeydict_dictsub.py` | `book-references/fluentpython/14-inheritance/` |
| POODR 2e — Metz | ch. 6 (inheritance), ch. 8 (composition) | The same requirement built both ways with the cost of each spelled out | https://github.com/skmetz/poodr2 (Ruby, no licence file) |

`examples/01_composition_over_inheritance.py` ports the first two side by side,
because they fail in opposite directions from the identical mistake — which is
the actual lesson: the caller cannot tell which parent they have.
