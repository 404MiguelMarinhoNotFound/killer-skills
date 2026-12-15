# Law of Demeter — and the case against it

**Sources**
- Ted Kaminski, *You should break the Law of Demeter* — https://www.tedinski.com/2018/12/18/the-law-of-demeter.html
- David Bryant Copeland, *The Law of Demeter Creates More Problems Than It Solves* — https://naildrivin5.com/blog/2020/01/22/law-of-demeter-creates-more-problems-than-it-solves.html
- Origin: Ian Holland / Karl Lieberherr, Northeastern University, 1987 — https://en.wikipedia.org/wiki/Law_of_Demeter

## The tradeoff

The rule says a method should only talk to its immediate collaborators, not
reach through them. The naive enforcement — wrap every chain in a delegating
method — is where it goes wrong. Kaminski's objection is that a local
expression like `a.b().c()` gets broken up and sprinkled into another class,
and you may paradoxically end up with **more** coupling: the wrapper method is
now permanent public API on a class that had no business knowing about `c`.

So the useful version is not "never chain". Kaminski relocates the question
from the **use site** (is this expression chained?) to the **declaration site**
(what does this class expose, and what does that force on its callers?).

## The genuine problem — coupling to a shape you do not own

```python
class JobRunner:
    def run(self, job: Job) -> None:
        memory = job.config.cluster.spark.executor_memory
        self._launch(job.name, memory)
```

`JobRunner` is now coupled to four types and their nesting. Any reshuffle of
the config tree breaks it, even though it needs exactly one string.

## The wrapper-bloat non-fix

```python
class Job:
    def executor_memory(self) -> str:
        return self.config.cluster.spark.executor_memory   # delegation

class Config:
    def executor_memory(self) -> str:
        return self.cluster.spark.executor_memory

class Cluster:
    def executor_memory(self) -> str:
        return self.spark.executor_memory
```

Three new public methods, each a permanent commitment, to satisfy a rule.
`Job`'s API now advertises a Spark detail. The coupling did not disappear — it
was distributed and made harder to delete. This is the outcome Kaminski warns
about, and it is why "add a delegating getter" is the wrong reflex.

Ousterhout names this failure independently and gives it a diagnosis worth
borrowing. In *A Philosophy of Software Design* (ch. 7, "Different Layer,
Different Abstraction") these are **pass-through methods** — methods that do
nothing but forward to another object. His objection is not the extra typing but
what it reveals: a pass-through method means two adjacent layers have the same
abstraction, so neither is carrying its weight. The interface grew while the
functionality did not, which is his definition of a shallow module.

That is the sharper form of the tension in this chapter. Obeying Demeter
mechanically does not remove a defect, it trades a chained expression for a
shallow layer — and Ousterhout would call the result worse, because a chain is
visible at the use site whereas a shallow layer hides in the class definition.

## The actual fix — pass what is needed, not the graph

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class LaunchSpec:
    name: str
    executor_memory: str


class JobRunner:
    def run(self, spec: LaunchSpec) -> None:
        self._launch(spec.name, spec.executor_memory)
```

The caller — which already knows the config shape and legitimately owns that
knowledge — does the navigation once, at the boundary:

```python
runner.run(LaunchSpec(job.name, job.config.cluster.spark.executor_memory))
```

`JobRunner` now depends on one flat type it owns, is trivially testable, and
survives any config restructuring.

## When chaining is fine

Do not "fix" these:

- **Fluent / builder APIs** designed for chaining: `df.filter(...).select(...)`.
- **Values you own end to end**, where the chain crosses no ownership boundary.
- **Standard library data structures**: `config["a"]["b"]` is not a Demeter
  violation worth a wrapper class.

## Working heuristic

Count the *ownership boundaries* a chain crosses, not the dots. Zero or one is
fine. Two or more means the callee is depending on a structure it does not own
— pass a flat value or a small owned type instead. Only introduce a delegating
method when it names a concept that genuinely belongs on that class, not merely
to shorten a chain.

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| A Philosophy of Software Design 2e — Ousterhout | ch. 7, "Different Layer, Different Abstraction" (§7.1 pass-through methods); ch. 8, "Pull Complexity Downwards" | The wrapper-bloat section above. Names the delegating-getter fix as its own smell and explains why: two layers sharing one abstraction | Book only |
| GOOS — Freeman & Pryce | ch. 6, "Object-Oriented Style"; ch. 20, "Listening to the Tests" | "Tell, don't ask", and the diagnosis that awkward test setup *is* the coupling reporting itself — the empirical way to find these | https://github.com/sf105/goos-code (Java, Apache-2.0) |
| POODR 2e — Metz | ch. 4, "Creating Flexible Interfaces", §4.5 | The train-wreck discussion with message-sequence diagrams that make the coupling visible rather than argued | https://github.com/skmetz/poodr2 (Ruby, no licence file) |

The two blog sources at the top of this file remain the primary statement of the
counter-argument; Ousterhout is the book-grade version of the same objection,
arrived at from a different direction.
