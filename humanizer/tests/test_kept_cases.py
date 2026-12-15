import pytest

from refindex import CANDIDATE_SECTIONS, load_index, load_kept_cases
from skill_sections import REFS
from textnorm import normalize

CASES = load_kept_cases(REFS / "kept-cases.md")
ENTRIES, _ = load_index(REFS / "INDEX.md")
IDS = [f"s{k.section}-{k.kind}-{k.file}-{k.line}" for k in CASES]


@pytest.mark.parametrize("kc", CASES, ids=IDS)
def test_quote_found_near_line(kc):
    lines = (REFS / kc.file).read_text(encoding="utf-8").splitlines()
    window = " ".join(lines[max(0, kc.line - 16): kc.line + 15])
    assert normalize(kc.quote) in normalize(window)


@pytest.mark.parametrize("kc", CASES, ids=IDS)
def test_quote_is_short_and_reasoned(kc):
    assert len(kc.quote.split()) <= 40
    assert kc.reason.startswith("Passes because:" if kc.kind == "kept" else "Fails because:")


def test_every_candidate_section_has_a_kept_case():
    assert {k.section for k in CASES if k.kind == "kept"} >= set(CANDIDATE_SECTIONS)


@pytest.mark.parametrize("n", [1, 2, 3, 4, 6, 7, 13])
def test_core_sections_span_two_genres(n):
    assert len({ENTRIES[k.file].genre for k in CASES if k.section == n and k.kind == "kept"}) >= 2


def test_a_strong_writer_has_a_default_case():
    assert any(k.kind == "default" and (k.file.startswith("ebert-") or k.file.startswith("jobs-")) for k in CASES)


def test_load_kept_cases_parses_sample(tmp_path):
    p = tmp_path / "kept-cases.md"
    p.write_text(
        "# Kept cases\n\n## §3 Sayings\n\n**Kept.** `a.md` line 4\n> A quote here.\nPasses because: cashed.\n\n"
        "**Default.** `b.md` line 9\n> Another one.\nFails because: nothing.\n",
        encoding="utf-8",
    )
    cases = load_kept_cases(p)
    assert [(c.section, c.kind, c.file, c.line) for c in cases] == [(3, "kept", "a.md", 4), (3, "default", "b.md", 9)]
    assert cases[0].quote == "A quote here." and cases[1].reason == "Fails because: nothing."
