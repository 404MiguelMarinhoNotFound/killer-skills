# Immutability and value objects

**Sources**
- Python docs, `dataclasses` — `frozen`/`eq`/`__hash__` interaction — https://docs.python.org/3/library/dataclasses.html
- attrs documentation (Hynek Schlawack et al.) — https://www.attrs.org/en/stable/api.html
- Glyph Lefkowitz, *The One Python Library Everyone Needs* — https://blog.glyph.im/2016/08/attrs.html
- attrs issue #3, *clean division between "value" and "object"* — https://github.com/python-attrs/attrs/issues/3
- attrs PR #60, *[RFC] Implement immutability* — https://github.com/python-attrs/attrs/pull/60

## The tradeoff

The attrs documentation is refreshingly honest on both halves: true immutability
is impossible in Python — `frozen` works by routing assignment through
`object.__setattr__` and can be bypassed the same way — and it carries a small
cost, since `__init__` is slightly slower with `frozen=True`.

You pay a little construction time and lose in-place mutation. You buy: safe
sharing across threads and processes, hashability (usable as dict keys and in
sets), and the elimination of action-at-a-distance bugs where a caller mutates
an object you are still holding.

**Rule: anything crossing a boundary is frozen by default.** Boundary means
process, thread, module, or public API. Mutable objects are for things with a
lifecycle you are deliberately managing.

## Values vs entities

The distinction attrs issue #3 works through, and the one that decides your
`__eq__`:

| | Value object | Entity |
|---|---|---|
| Identity | its attributes | a stable id |
| Two instances equal when | all fields match | ids match |
| Mutable | no | usually |
| Hashable | yes | by id, if at all |
| Examples | `Money`, `DateRange`, `EmbeddingConfig` | `User`, `Job`, `Session` |

## Value object done correctly

```python
from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class TokenBudget:
    prompt: int
    completion: int

    def __post_init__(self) -> None:
        # Invariant enforced at construction — impossible to build a bad one.
        if self.prompt < 0 or self.completion < 0:
            raise ValueError("token counts must be non-negative")

    @property
    def total(self) -> int:
        return self.prompt + self.completion

    def with_completion(self, completion: int) -> "TokenBudget":
        """Derive a new value instead of mutating."""
        return TokenBudget(self.prompt, completion)
```

Behaviour you get for free, and should rely on:

```python
a = TokenBudget(100, 50)
b = TokenBudget(100, 50)

a == b                    # True  — equality by value
{a, b}                    # {TokenBudget(100, 50)} — one element, hashable
a.prompt = 200            # FrozenInstanceError
```

## The `eq` / `frozen` / `__hash__` rules

This is the part people get wrong. From the dataclasses docs:

| `eq` | `frozen` | Result |
|---|---|---|
| `True` (default) | `True` | `__hash__` generated — hashable value object |
| `True` | `False` | `__hash__` set to `None` — **unhashable** |
| `False` | either | inherits `object.__hash__` — identity semantics |

The middle row is the trap. A plain `@dataclass` with default settings cannot go
in a set or be used as a dict key, and the error surfaces far from the
definition. If you want a hashable value, freeze it.

## Entity: mutable, identity-based

```python
from dataclasses import dataclass, field


@dataclass(eq=False)   # identity equality — two Sessions are never "the same"
class Session:
    session_id: str
    budget: TokenBudget                       # frozen value inside
    turns: list[str] = field(default_factory=list)

    def record(self, turn: str) -> None:
        self.turns.append(turn)
```

Note the composition: a mutable entity holding immutable values. That is the
normal, correct arrangement — not everything frozen, and not everything mutable.

## Mutable defaults

```python
@dataclass
class Bad:
    tags: list[str] = []          # ValueError at class creation — dataclasses
                                  # rejects mutable defaults outright
```

Use `field(default_factory=list)`. For frozen classes prefer a `tuple` field,
which is genuinely immutable — a frozen dataclass holding a `list` is only
shallowly frozen, and callers can still mutate the list through it.

## When *not* to freeze

- Objects with a genuine lifecycle: connections, sessions, accumulators.
- Hot loops constructing millions of instances where the extra `__init__` cost
  measures — profile before assuming this is you.
- Objects whose identity matters more than their contents (see the entity row).

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| Fluent Python 2e — Ramalho | ch. 11, "A Pythonic Object" | The `vector2d_v0` → `v3` progression: one class rebuilt four times, where `__hash__` and read-only properties arrive as consequences of earlier steps rather than as a rules list. The best available treatment of the `eq`/`hash` interaction in Python | `book-references/fluentpython/11-pythonic-obj/` |
| Effective Java 3e — Bloch | Item 17 ("Minimize mutability"), Item 11 (`hashCode`) | The five rules for an immutable class, and why "freeze everything" is a default rather than a dogma — the source of the "when not to freeze" list above | https://github.com/jbloch/effective-java-3e-source-code (Java, no licence file) |
| Effective Python 3e — Slatkin | Item 51 (dataclasses), Item 56 (immutable objects) | The Python-native answer, `frozen=True`, with the cases where it is the wrong call | `book-references/effectivepython/example_code/item_051.py`, `item_056.py` |
| Architecture Patterns with Python — Percival & Gregory | ch. 1 | `OrderLine` as a value object beside `Batch` as an entity — the values/entities split in a business domain rather than a geometric one | `book-references/cosmicpython-code/src/allocation/domain/model.py` |

For where the distinction originates, Evans ch. 5 introduces value objects and
Vernon ch. 6 gives them a full chapter with Java code at
https://github.com/VaughnVernon/IDDD_Samples.
