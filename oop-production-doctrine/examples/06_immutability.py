"""Value objects, built up one version at a time until they are correct.

Run:  python 06_immutability.py

Companion to references/06-immutability-value-objects.md.

Structured as a port of the pedagogy in Fluent Python 2e ch. 11, "A Pythonic
Object" (Ramalho), where `Vector2d` is rebuilt across `vector2d_v0` .. `v3` and
each version exists because the previous one failed at something. The domain
here is ours, not his, and so is the code; the *order* is his, because it is
better than a list of rules.

The rule this replaces: "a plain @dataclass is unhashable, remember to freeze
it." True, but forgettable. Below, each fix is forced by the failure printed
immediately above it, and v2 shows why the obvious fix is worse than the bug.
"""

from __future__ import annotations

from dataclasses import FrozenInstanceError, dataclass, field

# ---------------------------------------------------------------------------
# v0 -- the obvious first attempt. No __eq__.
# ---------------------------------------------------------------------------


@dataclass(eq=False)
class BudgetV0:
    prompt: int
    completion: int


# ---------------------------------------------------------------------------
# v1 -- add value equality. This silently removes hashability.
# ---------------------------------------------------------------------------


@dataclass                       # eq=True, frozen=False  ->  __hash__ = None
class BudgetV1:
    prompt: int
    completion: int


# ---------------------------------------------------------------------------
# v2 -- "fix" the hashing without freezing. The stdlib names this flag
#       `unsafe_hash` and means it.
# ---------------------------------------------------------------------------


@dataclass(unsafe_hash=True)     # hashable AND mutable: the hash goes stale
class BudgetV2:
    prompt: int
    completion: int


# ---------------------------------------------------------------------------
# v3 -- freeze. Equality, hashing and the invariant all become correct at once.
# ---------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class Budget:
    prompt: int
    completion: int

    def __post_init__(self) -> None:
        if self.prompt < 0 or self.completion < 0:
            raise ValueError("token counts must be non-negative")

    @property
    def total(self) -> int:
        return self.prompt + self.completion

    def with_completion(self, completion: int) -> Budget:
        """Derive a new value rather than mutating this one."""
        return Budget(self.prompt, completion)

    def __add__(self, other: Budget) -> Budget:
        return Budget(self.prompt + other.prompt,
                      self.completion + other.completion)


# ---------------------------------------------------------------------------
# v4 -- frozen is shallow. One more failure, one more fix.
# ---------------------------------------------------------------------------


@dataclass(frozen=True)
class ShallowlyFrozen:
    tags: list[str]              # frozen protects the BINDING, not the list


@dataclass(frozen=True)
class ProperlyFrozen:
    tags: tuple[str, ...]        # genuinely immutable contents


# ---------------------------------------------------------------------------
# The other half: an entity, whose identity is an id rather than its contents.
# ---------------------------------------------------------------------------


@dataclass(eq=False)
class Session:
    """Mutable entity holding immutable values -- the normal arrangement."""

    session_id: str
    budget: Budget
    turns: list[str] = field(default_factory=list)

    def record(self, turn: str, cost: Budget) -> None:
        self.turns.append(turn)
        self.budget = self.budget + cost     # rebind, never mutate the value


def main() -> None:
    print("v0 -- no __eq__")
    a0, b0 = BudgetV0(100, 50), BudgetV0(100, 50)
    assert a0 != b0, "v0 is supposed to compare by identity"
    print(f"  BudgetV0(100,50) == BudgetV0(100,50) -> {a0 == b0}")
    print("  identical contents, not equal. For a value, that is wrong.\n")

    print("v1 -- added value equality, lost hashability")
    a1, b1 = BudgetV1(100, 50), BudgetV1(100, 50)
    assert a1 == b1, "v1 is supposed to compare by value"
    assert BudgetV1.__hash__ is None, "defining __eq__ should have removed __hash__"
    print(f"  BudgetV1(100,50) == BudgetV1(100,50) -> {a1 == b1}   (fixed)")
    print(f"  __hash__ is now                      -> {BudgetV1.__hash__}")
    try:
        {a1}
    except TypeError as exc:
        print(f"  putting one in a set                 -> TypeError: {exc}")
    print("  defining __eq__ set __hash__ to None. Nothing warned you.\n")

    print("v2 -- unsafe_hash=True: hashable again, and now silently broken")
    a2 = BudgetV2(100, 50)
    seen = {a2}
    before = hash(a2)
    print(f"  hash before mutation -> {before}")
    a2.prompt = 200                          # legal: still mutable
    print(f"  hash after  mutation -> {hash(a2)}")
    assert hash(a2) != before, "mutating a hashed field should change the hash"
    assert a2 not in seen, "the whole point: the set can no longer find it"
    assert len(seen) == 1, "and the entry is still in there, unreachable"
    print(f"  a2 in seen           -> {a2 in seen}")
    print(f"  len(seen)            -> {len(seen)}")
    print("  the object is inside the set and the set cannot find it. The entry")
    print("  is unreachable and will never be collected. This is why the flag")
    print("  is called unsafe_hash and not enable_hash.\n")

    print("v3 -- frozen: equality, hashing and the invariant all hold")
    a, b = Budget(100, 50), Budget(100, 50)
    assert a == b and a is not b, "equal by value, distinct objects"
    assert len({a, b}) == 1, "hashable and deduplicating"
    print(f"  a == b        -> {a == b}")
    print(f"  a is b        -> {a is b}")
    print(f"  len({{a, b}})   -> {len({a, b})}   (deduplicates by value)")
    print(f"  a.total       -> {a.total}")
    print(f"  derived value -> {a.with_completion(75)}")
    frozen_seen = {a}
    try:
        a.prompt = 200  # type: ignore[misc]
    except FrozenInstanceError:
        print("  mutation      -> FrozenInstanceError, so the hash cannot go stale")
    assert a in frozen_seen, "frozen means the hash cannot drift out from under the set"
    print(f"  a in frozen_seen -> {a in frozen_seen}   (still findable)")
    try:
        Budget(-1, 0)
    except ValueError as exc:
        print(f"  invariant     -> ValueError: {exc}\n")

    print("v4 -- frozen is shallow")
    shallow = ShallowlyFrozen(["a"])
    shallow.tags.append("b")                 # allowed: the list is not frozen
    assert shallow.tags == ["a", "b"], "frozen protected the binding, not the list"
    print(f"  ShallowlyFrozen(['a']).tags.append('b') -> {shallow.tags}")
    try:
        hash(shallow)
    except TypeError as exc:
        print(f"  hash(shallow)                          -> TypeError: {exc}")
    proper = ProperlyFrozen(("a",))
    print(f"  ProperlyFrozen uses a tuple            -> {proper.tags}")
    print(f"  hash(proper)                           -> works ({hash(proper) != 0})")
    print("  freezing the field types matters as much as freezing the class.\n")

    print("entity vs value")
    session = Session("s-1", Budget(0, 0))
    session.record("hello", Budget(10, 5))
    session.record("again", Budget(20, 10))
    print(f"  budget accumulated by rebinding: {session.budget}")
    same = Session("s-1", Budget(0, 0)) == Session("s-1", Budget(0, 0))
    print(f"  two Sessions with equal contents are still distinct: {same}")
    print("  the entity is mutable and identity-based; the values it holds are")
    print("  neither. That split is the point of the chapter.\n")

    print(
        "rule: anything crossing a process, thread, module or API boundary is "
        "frozen by default. Mutability is for things with a lifecycle you are "
        "deliberately managing."
    )


if __name__ == "__main__":
    main()
