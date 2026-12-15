import re

import pytest

from refindex import article_files
from skill_sections import (
    REFS, ROOT, VARIANT_V310, between, body_words, frontmatter, keep_sections, section, sha, skill_text,
    voice_first_paragraph,
)

SECTION_8_SHA = "552f5c83972857b935399899cc24ec940208d29db68a9964116fe9ba4d3a1e1d"
VOICE_P1_SHA = "78501fbb1368536b302960d61e5f5d832493b391d33766a0ed69e6bf3c2706b6"


def T():
    return skill_text()


def test_frontmatter_name_and_length():
    fm = frontmatter(T())
    assert fm["name"] == "humanizer"
    assert 0 < len(fm["description"]) <= 1024


def test_section_8_unchanged():
    assert sha(section(T(), 8)) == SECTION_8_SHA


def test_voice_first_paragraph_unchanged():
    assert sha(voice_first_paragraph(T())) == VOICE_P1_SHA


def test_word_budget():
    assert body_words(T()) <= 6100


def test_frozen_variant_is_v310():
    assert frontmatter(skill_text(VARIANT_V310))["version"] == "3.1.0"


def test_description_is_trigger_only():
    d = frontmatter(T())["description"]
    assert d.startswith("Use when") and "writing sample" in d and "genre" in d


def test_every_referenced_file_exists():
    refs = set(re.findall(r"(?:references|scripts)/[\w\-]+\.(?:md|py)", T()))
    assert {"references/INDEX.md", "references/kept-cases.md", "references/baselines.md", "scripts/measure.py"} <= refs
    for r in refs:
        assert (ROOT / r).exists(), r


def test_pick_reference_is_first_step():
    how = between(T(), "## How to work", "### Voice")
    assert how.index("**Pick the reference.**") < how.index("**Mark the tells.**")


def test_embedded_mode_reads_card_only():
    assert "In embedded mode, read the card only." in T()


def test_none_card_mentioned():
    assert "use the `none` card" in T()


@pytest.mark.parametrize("n", keep_sections())
def test_keep_when_present(n):
    assert "**Keep when:**" in section(T(), n)


SUPERSEDED = [(1, "a belief the reader actually holds"), (2, "Keep it when it adds a fact"),
              (5, "a reader would actually weigh"), (6, "when the meaning needs three"),
              (7, "Writers also repeat an opening on purpose"),
              (9, "only when the source supports it and the meaning needs it"), (12, "wherever they appear")]


@pytest.mark.parametrize("n,phrase", SUPERSEDED)
def test_superseded_sentence_removed(n, phrase):
    if n in keep_sections():
        assert phrase not in section(T(), n)


def test_after_fixes():
    t = T()
    assert "prosperous industrial area of Chennai" in section(t, 13)
    assert "Her views have been cited in The New York Times and the BBC." not in section(t, 17)
    assert "not documented in the available sources" not in section(t, 23)


def test_one_sighting_sentence_replaced():
    t = T()
    assert "§1 to §5 justify an edit on one sighting" not in t
    assert "references/kept-cases.md" in t


def test_copy_guard_present():
    assert "Never reuse its sentences, its facts, or its writer's persona." in T()


def test_moves_subsection_present():
    assert "### Moves that make prose specific" in T()


def test_fiction_line_present():
    assert "deliberate repetition alone" in T()


def test_sample_filter_present():
    assert "This override covers rhythm, word choice, and punctuation." in T()


def test_human_default_note_present():
    assert "Being written by a person does not make a move good." in T()


def test_version_bumped():
    assert frontmatter(T())["version"] == "3.2.0"


def test_shipped_lines_not_copied_from_references():
    ref = " ".join(" ".join(p.read_text(encoding="utf-8").split()) for p in article_files(REFS))
    for line in T().splitlines():
        norm = " ".join(line.split())
        if len(norm) >= 60:
            assert norm not in ref, norm[:60]
