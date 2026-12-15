import pytest

from refindex import GENRES, MARKER, article_files, body, load_index, rel
from skill_sections import REFS

ENTRIES, CARDS = load_index(REFS / "INDEX.md")


def test_every_article_has_an_entry():
    assert set(ENTRIES) == {rel(p, REFS) for p in article_files(REFS)}


def test_genres_valid():
    assert {e.genre for e in ENTRIES.values()} <= set(GENRES) - {"none"}


def test_every_genre_has_a_card():
    assert set(CARDS) == set(GENRES)


def test_primary_matches_card_genre():
    for slug, card in CARDS.items():
        if card.primary:
            assert ENTRIES[card.primary].genre == slug
        for f in card.also:
            assert f in ENTRIES


def test_none_card_has_no_primary():
    assert CARDS["none"].primary is None


@pytest.mark.parametrize("file", sorted(ENTRIES))
def test_best_passages_inside_body(file):
    lines = (REFS / file).read_text(encoding="utf-8").splitlines()
    marker_line = lines.index(MARKER) + 1
    assert ENTRIES[file].best_passages
    for start, end in ENTRIES[file].best_passages:
        assert marker_line < start <= end <= len(lines)


@pytest.mark.parametrize("slug", [s for s in GENRES if s != "none"])
def test_primary_passages_are_a_readable_length(slug):
    entry = ENTRIES[CARDS[slug].primary]
    lines = (REFS / entry.file).read_text(encoding="utf-8").splitlines()
    marked = sum(len(" ".join(lines[a - 1:b]).split()) for a, b in entry.best_passages)
    total = len(body("\n".join(lines)).split())
    assert min(800, total) <= marked <= 2200


def test_load_index_parses_minimal_sample(tmp_path):
    p = tmp_path / "INDEX.md"
    p.write_text(
        "# Reference index\n\n## Genre cards\n\n### none\nPrimary: none\n\n### opinion\nPrimary: `a.md`\nAlso: `b.md`, `c.md`\n\n"
        "## Articles\n\n### a.md\nGenre: opinion\nBest passages: 3-9, 12-14\n",
        encoding="utf-8",
    )
    entries, cards = load_index(p)
    assert entries["a.md"].best_passages == ((3, 9), (12, 14))
    assert cards["none"].primary is None
    assert cards["opinion"].also == ("b.md", "c.md")
