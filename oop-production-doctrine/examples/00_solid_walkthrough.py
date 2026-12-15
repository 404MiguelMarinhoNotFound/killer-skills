"""SOLID applied to one system: a document ingestion pipeline.

Runnable end to end with no dependencies:  python 00_solid_walkthrough.py

Companion to references/00-solid-by-example.md. The point is not the domain --
it is that all five letters land on the SAME codebase, and you can see what each
one bought. Read `before` first, then `after`, then the test at the bottom that
only the `after` version makes possible.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Protocol

# ---------------------------------------------------------------------------
# BEFORE: works, ships, and is untestable without a network and a database.
# ---------------------------------------------------------------------------


class DocumentProcessorBefore:
    def __init__(self, api_key: str, db_url: str) -> None:
        # Constructor does work -> nothing downstream can be tested in isolation.
        self.client = _FakeVendorSDK(api_key)
        self.conn = _FakeDatabase(db_url)

    def process(self, path: str, fmt: str = "pdf") -> None:
        if fmt == "pdf":                      # edited for every new format
            text = f"pdf-text-of-{path}"
        elif fmt == "docx":
            text = f"docx-text-of-{path}"
        else:
            raise ValueError(fmt)

        chunks = [text[i : i + 8] for i in range(0, len(text), 8)]
        vectors = [self.client.embed(c) for c in chunks]

        for chunk, vector in zip(chunks, vectors):
            self.conn.insert(chunk, vector)
        print(f"Processed {len(chunks)} chunks")   # reporting welded in too


# ---------------------------------------------------------------------------
# AFTER
# ---------------------------------------------------------------------------

# --- S: one type per reason-to-change -------------------------------------


@dataclass(frozen=True)
class Chunk:
    document_id: str
    ordinal: int
    text: str


@dataclass(frozen=True)
class IngestionResult:
    document_id: str
    chunk_count: int


class EmptyDocumentError(Exception):
    pass


class UnsupportedFormatError(Exception):
    pass


class FixedWidthChunker:
    """One reason to change: the chunking strategy."""

    def __init__(self, width: int = 8) -> None:
        if width <= 0:
            raise ValueError("width must be positive")   # invariant at construction
        self._width = width

    def chunk(self, document_id: str, text: str) -> list[Chunk]:
        return [
            Chunk(document_id, ordinal, text[start : start + self._width])
            for ordinal, start in enumerate(range(0, len(text), self._width))
        ]


# --- O: new formats are new classes, not edits to a tested one ------------


class TextExtractor(Protocol):
    def supports(self, path: str) -> bool: ...
    def extract(self, path: str) -> str: ...


class PdfExtractor:
    def supports(self, path: str) -> bool:
        return path.endswith(".pdf")

    def extract(self, path: str) -> str:
        return f"pdf-text-of-{path}"


class DocxExtractor:
    def supports(self, path: str) -> bool:
        return path.endswith(".docx")

    def extract(self, path: str) -> str:
        return f"docx-text-of-{path}"


class ExtractorRegistry:
    def __init__(self, extractors: list[TextExtractor]) -> None:
        self._extractors = list(extractors)

    def extract(self, path: str) -> str:
        for extractor in self._extractors:
            if extractor.supports(path):
                return extractor.extract(path)
        raise UnsupportedFormatError(path)


# --- L: a subtype that lies, and the version that does not ----------------


class BrokenScannedPdfExtractor(PdfExtractor):
    """VIOLATION. Base promises str; this returns None on empty OCR.

    Type checkers accept it. Callers doing len(text) crash at runtime.
    """

    def extract(self, path: str):          # noqa: ANN201 - deliberately wrong
        return None


class ScannedPdfExtractor:
    """Correct: honours the contract, and narrows `supports` instead."""

    def supports(self, path: str) -> bool:
        return path.endswith(".scan.pdf")

    def extract(self, path: str) -> str:
        return ""                          # empty is still a str


# --- I: narrow protocols, so fakes stay small -----------------------------


class ChunkWriter(Protocol):
    def save(self, chunks: list[Chunk]) -> None: ...


class ChunkSearcher(Protocol):
    def search(self, vector: list[float], k: int) -> list[Chunk]: ...


# --- D: policy depends on interfaces we own -------------------------------


class Embedder(Protocol):
    def embed(self, texts: list[str]) -> list[list[float]]: ...


@dataclass(frozen=True)
class IngestionPipeline:
    """The whole policy. No network, no database, no vendor import."""

    extractor: ExtractorRegistry
    chunker: FixedWidthChunker
    embedder: Embedder
    writer: ChunkWriter

    def ingest(self, document_id: str, path: str) -> IngestionResult:
        text = self.extractor.extract(path)
        chunks = self.chunker.chunk(document_id, text)
        if not chunks:
            raise EmptyDocumentError(path)
        self.embedder.embed([c.text for c in chunks])
        self.writer.save(chunks)
        return IngestionResult(document_id, len(chunks))


# --- Adapters: the only classes that know about the outside world ---------


class _FakeVendorSDK:
    def __init__(self, api_key: str) -> None:
        self.api_key = api_key

    def embed(self, text: str) -> list[float]:
        return [float(len(text))]


class _FakeDatabase:
    def __init__(self, url: str) -> None:
        self.url = url
        self.rows: list[tuple[str, list[float]]] = []

    def insert(self, chunk: str, vector: list[float]) -> None:
        self.rows.append((chunk, vector))


@dataclass(frozen=True)
class VendorEmbedder:
    sdk: _FakeVendorSDK

    def embed(self, texts: list[str]) -> list[list[float]]:
        return [self.sdk.embed(t) for t in texts]


@dataclass(frozen=True)
class DatabaseChunkWriter:
    db: _FakeDatabase

    def save(self, chunks: list[Chunk]) -> None:
        for chunk in chunks:
            self.db.insert(chunk.text, [])


# --- Test doubles: tiny, because the protocols are narrow -----------------


class InMemoryWriter:
    def __init__(self) -> None:
        self.saved: list[Chunk] = []

    def save(self, chunks: list[Chunk]) -> None:
        self.saved.extend(chunks)


class ZeroEmbedder:
    def __init__(self, dimensions: int = 4) -> None:
        self.dimensions = dimensions

    def embed(self, texts: list[str]) -> list[list[float]]:
        return [[0.0] * self.dimensions for _ in texts]


def _build_test_pipeline() -> tuple[IngestionPipeline, InMemoryWriter]:
    writer = InMemoryWriter()
    pipeline = IngestionPipeline(
        extractor=ExtractorRegistry([PdfExtractor(), DocxExtractor()]),
        chunker=FixedWidthChunker(width=8),
        embedder=ZeroEmbedder(),
        writer=writer,
    )
    return pipeline, writer


def main() -> None:
    pipeline, writer = _build_test_pipeline()

    # No API key, no database, no network -- that is what D bought.
    result = pipeline.ingest("doc-1", "report.pdf")
    assert result.chunk_count == len(writer.saved)
    assert all(c.document_id == "doc-1" for c in writer.saved)
    print(f"ingested {result.chunk_count} chunks with zero infrastructure")

    # O: a new format needed no edit to ExtractorRegistry.
    assert pipeline.ingest("doc-2", "memo.docx").chunk_count > 0
    print("docx handled by adding a class, not editing one")

    # Unsupported formats fail loudly at the boundary.
    try:
        pipeline.ingest("doc-3", "image.tiff")
    except UnsupportedFormatError as exc:
        print(f"unsupported format rejected: {exc}")

    # L: the broken subtype type-checks, then breaks the caller.
    try:
        len(BrokenScannedPdfExtractor().extract("scan.pdf"))
    except TypeError as exc:
        print(f"Liskov violation surfaced only at runtime: {exc}")

    # The corrected version substitutes cleanly.
    assert isinstance(ScannedPdfExtractor().extract("x.scan.pdf"), str)
    print("corrected subtype honours the contract")


if __name__ == "__main__":
    main()
