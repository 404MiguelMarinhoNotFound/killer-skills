# SOLID, worked through one system

The problem with SOLID examples is that each letter is usually demonstrated on
a different toy. That teaches the definitions and hides the interactions. This
file builds **one** system — a document ingestion service — and applies the
letters in sequence, showing what each one changes and what it costs.

Runnable version: `examples/00_solid_walkthrough.py`.

## The starting point

A single class that works, and that every reviewer has seen a hundred times.

```python
class DocumentProcessor:
    def __init__(self, api_key: str, db_url: str) -> None:
        self.client = OpenAI(api_key=api_key)          # constructor does work
        self.conn = psycopg2.connect(db_url)           # and again

    def process(self, path: str, fmt: str = "pdf") -> None:
        if fmt == "pdf":
            text = extract_pdf(path)
        elif fmt == "docx":
            text = extract_docx(path)
        elif fmt == "html":
            text = extract_html(path)

        chunks = [text[i:i + 500] for i in range(0, len(text), 500)]

        vectors = []
        for chunk in chunks:
            r = self.client.embeddings.create(input=chunk, model="text-embedding-3")
            vectors.append(r.data[0].embedding)

        cur = self.conn.cursor()
        for chunk, vector in zip(chunks, vectors):
            cur.execute("INSERT INTO chunks VALUES (%s, %s)", (chunk, vector))
        self.conn.commit()

        print(f"Processed {len(chunks)} chunks from {path}")
```

It is testable only with a database, a network connection, and an API key. Every
letter below removes one specific reason for that.

---

## S — Single Responsibility

**The test:** list the reasons this class would be edited.

1. A new file format is supported.
2. The chunking strategy changes.
3. The embedding vendor changes.
4. The storage schema changes.
5. The output/reporting format changes.

Five reasons, five different stakeholders. Split along those seams:

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Chunk:
    document_id: str
    ordinal: int
    text: str


class FixedWidthChunker:
    def __init__(self, width: int = 500) -> None:
        self._width = width

    def chunk(self, document_id: str, text: str) -> list[Chunk]:
        return [
            Chunk(document_id, i, text[start:start + self._width])
            for i, start in enumerate(range(0, len(text), self._width))
        ]
```

Note what did *not* happen: this was not split into `ChunkerManager`,
`ChunkerFactory` and `ChunkerHelper`. Splitting by axis of change is not the
same as splitting by ceremony — that is the modular-mirage smell in reference 09.

**Cost:** more files. Worth it here because the five reasons are genuinely
different; not worth it for a class with one reason and three methods.

---

## O — Open/Closed

The format dispatch is the part that gets edited every time a format is added.
That is a closed-for-modification failure.

```python
from typing import Protocol


class TextExtractor(Protocol):
    def supports(self, path: str) -> bool: ...
    def extract(self, path: str) -> str: ...


class PdfExtractor:
    def supports(self, path: str) -> bool:
        return path.endswith(".pdf")

    def extract(self, path: str) -> str:
        return extract_pdf(path)


class ExtractorRegistry:
    """Adding a format means adding a class, not editing this one."""

    def __init__(self, extractors: list[TextExtractor]) -> None:
        self._extractors = extractors

    def extract(self, path: str) -> str:
        for extractor in self._extractors:
            if extractor.supports(path):
                return extractor.extract(path)
        raise UnsupportedFormatError(path)
```

**The honest caveat.** This is the most over-applied letter. If there is exactly
one format and no concrete plan for a second, the `if/elif` was fine and the
registry is speculative complexity. Apply O when the second variant *arrives* —
that is when you learn the real axis of variation, which is the same argument as
the rule of three in reference 03.

---

## L — Liskov

Now that extractors are a family, the substitution rule has teeth. This subtype
type-checks and breaks callers:

```python
class ScannedPdfExtractor(PdfExtractor):
    def extract(self, path: str) -> str:
        text = ocr(path)
        if not text:
            return None          # violation: base promises str
```

The registry's caller does `len(text)` and gets `TypeError` from a call site
that never mentioned OCR. A subtype must not narrow the return type, add
exception types, or strengthen preconditions. Full treatment in reference 04.

Correct version — honour the contract, or do not claim the type:

```python
class ScannedPdfExtractor:
    def supports(self, path: str) -> bool:
        return path.endswith(".pdf") and is_scanned(path)

    def extract(self, path: str) -> str:
        return ocr(path) or ""     # empty is still a str
```

---

## I — Interface Segregation

The storage interface has grown to serve every client:

```python
class ChunkStore(Protocol):
    def save(self, chunks: list[Chunk]) -> None: ...
    def delete_document(self, document_id: str) -> None: ...
    def search(self, vector: list[float], k: int) -> list[Chunk]: ...
    def reindex(self) -> None: ...
    def stats(self) -> dict: ...
```

The ingestion pipeline only saves. Its test fake must implement five methods,
four of which are `...`. Those stub bodies are the diagnostic:

```python
class ChunkWriter(Protocol):
    def save(self, chunks: list[Chunk]) -> None: ...


class ChunkSearcher(Protocol):
    def search(self, vector: list[float], k: int) -> list[Chunk]: ...
```

The production `PostgresChunkStore` still implements everything — structurally,
without declaring anything. Only the *dependency declarations* narrowed. Full
treatment in reference 07.

---

## D — Dependency Inversion

The last two hard dependencies are the vendor SDK and the database driver.
Define the interfaces in *your* vocabulary, and let adapters implement them:

```python
class Embedder(Protocol):
    def embed(self, texts: list[str]) -> list[list[float]]: ...


@dataclass(frozen=True)
class IngestionPipeline:
    extractor: ExtractorRegistry
    chunker: FixedWidthChunker
    embedder: Embedder
    writer: ChunkWriter

    def ingest(self, document_id: str, path: str) -> IngestionResult:
        text = self.extractor.extract(path)
        chunks = self.chunker.chunk(document_id, text)
        if not chunks:
            raise EmptyDocumentError(path)
        vectors = self.embedder.embed([c.text for c in chunks])
        self.writer.save(chunks)
        return IngestionResult(document_id=document_id, chunk_count=len(chunks))
```

`ingest` is now eight lines, contains the entire policy, and touches no
infrastructure. It returns a result object rather than printing — the reporting
responsibility moved out with S.

The whole thing is testable with no network, no database, no key:

```python
def test_ingest_counts_chunks() -> None:
    pipeline = IngestionPipeline(
        extractor=StubExtractor("hello world" * 100),
        chunker=FixedWidthChunker(width=100),
        embedder=ZeroEmbedder(dimensions=8),
        writer=InMemoryWriter(),
    )
    result = pipeline.ingest("doc-1", "irrelevant.pdf")
    assert result.chunk_count == 11
```

---

## What each letter actually bought

| Letter | Removed | Cost |
|---|---|---|
| S | five change-reasons tangled in one class | more files |
| O | editing a tested class to add a format | speculative if applied early |
| L | a subtype that breaks callers silently | some hierarchies must split |
| I | fakes implementing methods nobody calls | more protocol declarations |
| D | network, DB and API key in every test | one adapter class per dependency |

The ordering matters: S makes the seams visible, D makes them testable, and
O/L/I only become meaningful once there is a family of things to vary. Applying
O and I to a class that has not yet been split by S produces ceremony without
benefit.

## Book sources

| Source | Where in it | What it grounds here | Code |
|---|---|---|---|
| Architecture Patterns with Python — Percival & Gregory | ch. 1–4, 13 | One domain carried across all five letters, with the tests only the refactored version makes possible — the structure this file imitates | `book-references/cosmicpython-code/` — file-by-file map in `book-references/INDEX.md` |
| Effective Python 3e — Slatkin | ch. 7, Items 48–57 | Runnable Python per idea. Item 49 (polymorphism over `isinstance`) is a cleaner statement of the O section above than the registry is | `book-references/effectivepython/example_code/` |
| Agile Software Development — R. C. Martin | ch. 8 (SRP), 9 (OCP), 10 (LSP), 11 (DIP), 12 (ISP) | The original essays, each with a worked example and a stated cost. Note the book orders DIP before ISP | Book only |
| Clean Architecture — R. C. Martin | ch. 7–11 | The modern restatement. Argument only — no code to mine | Book only |

For the dependency-inversion arc specifically, read the cosmicpython files in
this order: `domain/model.py`, `service_layer/handlers.py`,
`service_layer/unit_of_work.py`, `bootstrap.py`.
