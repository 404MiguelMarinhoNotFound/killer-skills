# Measured failure modes of LLM-generated OOP

**Sources**
- *AI-Generated Smells: An Analysis of Code and Architecture in LLM- and Agent-Driven Development* — https://arxiv.org/abs/2605.02741 (preprint; verify peer-review status before citing as reviewed)
- Debalina Ghosh Paul, Hong Zhu, Ian Bayley, *Investigating The Smells of LLM Generated Code* — https://arxiv.org/abs/2510.03029 (also published by IEEE as *Does LLM Generated Code Smell?*)

## Why this file exists

This is the self-review reference. The findings below are measured, not
anecdotal, and they say something uncomfortable: the defects concentrate in
exactly the OOP concepts this doctrine covers, and better prompting does not
fix them.

## What the studies found

**Smells increase sharply versus reference solutions.** Paul, Zhu and Bayley
measured an average smell increase of 63.34% across models — 73.35% for
implementation smells and 21.42% for design smells — ranging from 42.28%
(Falcon) to 84.97% (Codex).

**Encapsulation and OOP are the worst-hit topics.** The same study found
encapsulation worsened by 138.53% and OOP by 101.88%, with the single largest
increase being 165.38% on encapsulation. The concepts most central to
production design are the ones that degrade most.

**Decay scales with volume, not with sloppiness.** The AI-Generated Smells study
reports a near-perfect correlation between total lines of code and architectural
smells (ρ = 0.94, p < 0.001), and a strong one for file count (ρ = 0.72,
p < 0.001). More generated code means disproportionately more architectural
decay.

**Prompt specificity does not help.** That study found requirement specificity
had no statistically significant impact on any smell category (p > 0.8). This
is the important one: you cannot prompt your way out of these defects. They
have to be caught structurally, at review time — which is what the checklist
below is for.

**God Class and "Modular Mirage".** At multi-file scale the dominant
architectural smells are the god class and superficial modularity that lacks
real semantic cohesion — many files, clean-looking names, no actual separation
of concerns.

## The recurring failure catalogue

Check generated OO code against each of these before returning it.

**God class.** One class that decides, performs I/O, and formats output. Usually
signalled by a constructor taking six unrelated arguments, or a name containing
`Manager`, `Handler`, `Processor`, or `Service` with no narrower meaning.
→ Split by axis of change (SKILL.md core rules).

**Modular mirage.** Files split by *layer name* rather than by responsibility,
so `services/`, `helpers/` and `utils/` all import each other freely. Directory
structure is not architecture.
→ Ask what would have to change together. That is the module.

**Gratuitous inheritance.** `class MyThing(SomeVendorClass)` for reuse, or a
`Base*` class introduced when there is exactly one subclass.
→ Reference 01.

**Premature interface.** An ABC or Protocol with a single implementation and no
test double, written "for extensibility".
→ Reference 02, decision procedure step 3.

**Anaemic objects with ceremony.** A class holding only fields, wrapped in
`get_x`/`set_x` methods that do nothing.
→ Frozen dataclass, or put the behaviour where the data is.

**Constructor that does work.** Building a session, opening a connection, or
reading `os.environ` inside `__init__`.
→ Inject it. This single fix makes most generated classes testable.

**Validation nowhere or everywhere.** Either no invariant checking at all, or
the same defensive `if not x: raise` repeated in every method because the
constructor did not guarantee anything.
→ Validate once, at construction.

**Over-mocking.** Tests that patch the unit under test's own collaborators so
thoroughly they assert only that the mock was called.
→ A fake implementing a narrow protocol (reference 07). If mocking is painful,
that is a design signal, not a testing problem.

**Flag-parameterised methods.** `def process(data, is_batch=False, legacy=False)`.
→ Reference 03; two functions, not one with a truth table.

**Exception swallowing.** `except Exception: pass` or catching broadly and
returning `None`, which silently violates the caller's contract.
→ Reference 04; narrowing a return type is a substitution failure.

## Applying this to your own output

The volume correlation is the practical lesson: the more code a task produces,
the more deliberately it needs structuring. When a task is large, do not write
it all and review at the end — establish the boundaries first (what depends on
what, what is injected, where I/O lives), then fill them in. And since prompt
specificity does not prevent these defects, run the checklist even when the
request was detailed and the code looks clean.
