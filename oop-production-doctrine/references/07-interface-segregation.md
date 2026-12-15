# Interface Segregation — the test double tells you

**Sources**
- Robert C. Martin's ISP statement — "clients should not be forced to depend on methods they do not use"; fat interfaces cost more to implement, mock or stub — https://www.oreilly.com/library/view/hands-on-dependency-injection/9781789132762/90b7cf03-764d-4eef-9f88-94de4b166c04.xhtml
- Jorge Ortiz-Fuentes, *Unit testing: mock test doubles* (Rust, but the clearest published demonstration of the stub-method smell) — https://jorgeortiz.dev/posts/rust_unit_testing_test_doubles_mock/

> **Source note.** The argument below is Freeman & Pryce's, from *Growing
> Object-Oriented Software, Guided by Tests* — see the Book sources section at
> the end. The Python examples are original to this doctrine; the reasoning is
> not. Their code is Java, and the clearest published demonstration in a
> non-Java language happens to be the Rust post above.

## The tradeoff

ISP is usually taught abstractly and lands as "make interfaces small", which is
useless guidance on its own — small how, split on what axis?

The practical form: **the pain shows up in your fakes.** If writing a test
double forces you to implement methods the test does not care about, the
interface is broader than any single client needs. That stub method is not
noise; it is the axis to split on, handed to you for free.

This is Freeman & Pryce's central claim in GOOS, where it is a general method
rather than an ISP tactic: difficulty in a test is a design report, not a
testing inconvenience (ch. 20, "Listening to the Tests"). Their companion rule,
*only mock types that you own* (ch. 8), is what makes the signal trustworthy —
a fake you were forced to write against your own interface tells you something
about your design, whereas a fake of a third-party type only tells you that the
third party has a wide API, which you already knew and cannot fix.

The cost of over-splitting is real too: five one-method protocols where one
three-method protocol would do makes call sites verbose. Split when a *client*
demonstrably needs a subset — not preemptively.

## The smell

```python
from typing import Protocol


class DocumentStore(Protocol):
    def read(self, doc_id: str) -> bytes: ...
    def write(self, doc_id: str, blob: bytes) -> None: ...
    def delete(self, doc_id: str) -> None: ...
    def list_versions(self, doc_id: str) -> list[str]: ...
    def stream(self, doc_id: str) -> "Iterator[bytes]": ...


class Summariser:
    def __init__(self, store: DocumentStore) -> None:
        self._store = store

    def summarise(self, doc_id: str) -> str:
        return self._llm.complete(self._store.read(doc_id).decode())
```

`Summariser` reads. That is all it does. But its test double must satisfy the
whole interface:

```python
class FakeStore:
    def __init__(self, docs: dict[str, bytes]) -> None:
        self._docs = docs

    def read(self, doc_id: str) -> bytes:
        return self._docs[doc_id]

    # Everything below exists only to satisfy the type. None of it is used.
    def write(self, doc_id: str, blob: bytes) -> None: ...
    def delete(self, doc_id: str) -> None: ...
    def list_versions(self, doc_id: str) -> list[str]: ...
    def stream(self, doc_id: str): ...
```

Four dead methods. Worse, when `DocumentStore` gains a sixth method next
quarter, this fake breaks — and so does every other fake in the suite, none of
which care.

## The split

Cut along what clients actually use:

```python
class DocumentReader(Protocol):
    def read(self, doc_id: str) -> bytes: ...


class DocumentWriter(Protocol):
    def write(self, doc_id: str, blob: bytes) -> None: ...
    def delete(self, doc_id: str) -> None: ...


class VersionedDocuments(DocumentReader, DocumentWriter, Protocol):
    """Compose where a client genuinely needs the union."""
    def list_versions(self, doc_id: str) -> list[str]: ...


class Summariser:
    def __init__(self, reader: DocumentReader) -> None:   # narrowest need
        self._reader = reader
```

The fake collapses to what the test is actually about:

```python
class FakeReader:
    def __init__(self, docs: dict[str, bytes]) -> None:
        self._docs = docs

    def read(self, doc_id: str) -> bytes:
        return self._docs[doc_id]
```

The concrete production class still implements everything — `S3DocumentStore`
satisfies all three protocols structurally without declaring anything. Only the
*dependency declarations* got narrower, which is the whole point.

## Why this beats reaching for `Mock`

`unittest.mock.Mock` makes the fat interface painless by auto-generating every
method, which removes the signal. The stub-method pain is diagnostic — silencing
it with a magic mock means the design feedback never arrives, and the test now
passes whether or not the interface is coherent.

## Practical rule

Type each dependency at the **narrowest interface that client needs**. When you
catch yourself writing a method body of `...` in a fake, stop: that is the
split, and the compiler just found it for you.

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| GOOS — Freeman & Pryce | ch. 6 ("Object-Oriented Style"), ch. 8 ("Only Mock Types That You Own"), ch. 20 ("Listening to the Tests") | The whole tradeoff above: interfaces discovered one role at a time from the caller's need, with test friction as the pressure that keeps them narrow | https://github.com/sf105/goos-code (Java, Apache-2.0) |
| Working Effectively with Legacy Code — Feathers | ch. 10, "I Can't Run This Method in a Test Harness"; the Extract Interface recipe | The remedial view — fat interfaces discovered after the fact, and the mechanical steps out. Where the stub-method count comes from when you did not design for it | Book only |
| Agile Software Development — R. C. Martin | ch. 12 (ISP) | The original chapter and the Xerox printer story, with C++ | Book only |
| Object Design — Wirfs-Brock & McKean | role stereotypes | Vocabulary for *why* a fat interface is two roles, which helps when naming the split | Book only |

This closes the gap `sources.md` previously flagged for this chapter: the
argument is now attributed, even though the Python code demonstrating it
remains original.
