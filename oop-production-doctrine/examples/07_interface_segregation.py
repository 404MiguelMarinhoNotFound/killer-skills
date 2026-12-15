"""Interface Segregation: your test doubles tell you where to split.

Run:  python 07_interface_segregation.py

Companion to references/07-interface-segregation.md.

The diagnostic is mechanical: count the `...` bodies in your fakes. Each one is
a method some client was forced to depend on and never calls. That count is the
split, handed to you for free -- unless you silence it with a magic mock.
"""

from __future__ import annotations

import ast
import inspect
import textwrap
from dataclasses import dataclass
from typing import Iterator, Protocol
from unittest.mock import MagicMock

# ---------------------------------------------------------------------------
# BEFORE: one fat interface serving every client.
# ---------------------------------------------------------------------------


class DocumentStore(Protocol):
    def read(self, doc_id: str) -> bytes: ...
    def write(self, doc_id: str, blob: bytes) -> None: ...
    def delete(self, doc_id: str) -> None: ...
    def list_versions(self, doc_id: str) -> list[str]: ...
    def stream(self, doc_id: str) -> Iterator[bytes]: ...


@dataclass
class SummariserBefore:
    store: DocumentStore          # declares a dependency on 5 methods

    def summarise(self, doc_id: str) -> str:
        return self.store.read(doc_id).decode()[:20]   # uses exactly 1


class FakeStoreBefore:
    """The test double the fat interface forces you to write."""

    def __init__(self, docs: dict[str, bytes]) -> None:
        self._docs = docs

    def read(self, doc_id: str) -> bytes:
        return self._docs[doc_id]

    # Everything below exists ONLY to satisfy the type. Four dead methods --
    # and when DocumentStore grows a sixth, every fake in the suite breaks.
    def write(self, doc_id: str, blob: bytes) -> None: ...
    def delete(self, doc_id: str) -> None: ...
    def list_versions(self, doc_id: str) -> list[str]: ...
    def stream(self, doc_id: str) -> Iterator[bytes]: ...


# ---------------------------------------------------------------------------
# AFTER: split along what clients actually use.
# ---------------------------------------------------------------------------


class DocumentReader(Protocol):
    def read(self, doc_id: str) -> bytes: ...


class DocumentWriter(Protocol):
    def write(self, doc_id: str, blob: bytes) -> None: ...
    def delete(self, doc_id: str) -> None: ...


class VersionedDocuments(DocumentReader, DocumentWriter, Protocol):
    """Compose where a client genuinely needs the union."""

    def list_versions(self, doc_id: str) -> list[str]: ...


@dataclass
class Summariser:
    reader: DocumentReader        # narrowest interface this client needs

    def summarise(self, doc_id: str) -> str:
        return self.reader.read(doc_id).decode()[:20]


@dataclass
class Archiver:
    documents: VersionedDocuments  # genuinely needs read + write + versions

    def archive(self, doc_id: str) -> int:
        versions = self.documents.list_versions(doc_id)
        self.documents.write(f"{doc_id}.archived", self.documents.read(doc_id))
        return len(versions)


class FakeReader:
    """The fake, after splitting. One method, because one is all that is used."""

    def __init__(self, docs: dict[str, bytes]) -> None:
        self._docs = docs

    def read(self, doc_id: str) -> bytes:
        return self._docs[doc_id]


# ---------------------------------------------------------------------------
# The production class still implements EVERYTHING -- structurally.
# ---------------------------------------------------------------------------


class S3DocumentStore:
    """Satisfies all three protocols without declaring any of them.

    Only the DEPENDENCY DECLARATIONS narrowed. The concrete class is unchanged.
    """

    def __init__(self) -> None:
        self._blobs: dict[str, bytes] = {}
        self._versions: dict[str, list[str]] = {}

    def read(self, doc_id: str) -> bytes:
        return self._blobs[doc_id]

    def write(self, doc_id: str, blob: bytes) -> None:
        self._blobs[doc_id] = blob
        self._versions.setdefault(doc_id, []).append(f"v{len(self._versions) + 1}")

    def delete(self, doc_id: str) -> None:
        self._blobs.pop(doc_id, None)

    def list_versions(self, doc_id: str) -> list[str]:
        return self._versions.get(doc_id, [])

    def stream(self, doc_id: str) -> Iterator[bytes]:
        yield self._blobs[doc_id]


def _is_stub(node: ast.AST) -> bool:
    """True if a parsed function body is nothing but `...` or `pass`."""
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        return False
    statements = [
        s for s in node.body
        if not (isinstance(s, ast.Expr)
                and isinstance(s.value, ast.Constant)
                and isinstance(s.value.value, str))      # ignore a docstring
    ]
    if len(statements) != 1:
        return False
    only = statements[0]
    if isinstance(only, ast.Pass):
        return True
    return (isinstance(only, ast.Expr)
            and isinstance(only.value, ast.Constant)
            and only.value.value is Ellipsis)


def _count_stub_methods(cls: type) -> int:
    """Count methods whose body is just `...` -- the ISP diagnostic.

    Parses rather than string-matches: a signature like
    `def write(self, doc_id: str) -> None: ...` contains colons in its
    annotations, so splitting on `:` finds the annotation, never the body.
    """
    stubs = 0
    for name, member in vars(cls).items():
        if name.startswith("_") or not callable(member):
            continue
        try:
            source = textwrap.dedent(inspect.getsource(member))
            parsed = ast.parse(source).body[0]
        except (OSError, TypeError, SyntaxError, IndexError):
            continue
        if _is_stub(parsed):
            stubs += 1
    return stubs


def _protocol_method_count(protocol: type) -> int:
    """Methods a Protocol requires, including inherited ones.

    `__protocol_attrs__` would be the direct route, but it only exists on
    Python 3.12+ and these examples target 3.10+.
    """
    names: set[str] = set()
    for klass in protocol.__mro__:
        if klass.__name__ in {"Protocol", "Generic", "object"}:
            continue
        names.update(
            name for name, value in vars(klass).items()
            if callable(value) and not name.startswith("_")
        )
    return len(names)


def main() -> None:
    docs = {"doc-1": b"the quick brown fox jumps over the lazy dog"}

    print("before the split")
    assert SummariserBefore(FakeStoreBefore(docs)).summarise("doc-1")
    print(f"  Summariser depends on {_protocol_method_count(DocumentStore)} methods, "
          "uses 1")
    print(f"  FakeStoreBefore stub methods: {_count_stub_methods(FakeStoreBefore)}"
          "  <-- the diagnostic")

    print("\nafter the split")
    fake = FakeReader(docs)
    assert Summariser(fake).summarise("doc-1") == "the quick brown fox "
    print(f"  Summariser depends on {_protocol_method_count(DocumentReader)} method")
    print(f"  FakeReader stub methods: {_count_stub_methods(FakeReader)}")

    print("\nproduction class unchanged -- satisfies all three structurally")
    store = S3DocumentStore()
    store.write("doc-1", docs["doc-1"])
    print(f"  Summariser(store) -> {Summariser(store).summarise('doc-1')!r}")
    print(f"  Archiver(store)   -> archived over {Archiver(store).archive('doc-1')} "
          "version(s)")

    print("\nwhy MagicMock hides the signal")
    mock_store = MagicMock()
    mock_store.read.return_value = b"mocked content here for the summary"
    SummariserBefore(mock_store).summarise("doc-1")
    print("  MagicMock auto-generates all 5 methods -> zero stub pain -> zero")
    print("  design feedback. The test passes whether or not the interface is")
    print("  coherent. The pain was the point.")

    print(
        "\nrule: type each dependency at the NARROWEST interface that client "
        "needs. A `...` body in a fake is the compiler showing you the split."
    )


if __name__ == "__main__":
    main()
