import pytest

from refindex import MARKER, article_files, body
from skill_sections import REFS

ARTICLES = article_files(REFS)


@pytest.mark.parametrize("path", ARTICLES, ids=lambda p: p.name)
def test_exactly_one_marker(path):
    assert path.read_text(encoding="utf-8").count(MARKER) == 1


@pytest.mark.parametrize("path", ARTICLES, ids=lambda p: p.name)
def test_no_mojibake(path):
    t = path.read_text(encoding="utf-8")
    assert "â€" not in t and "Â" not in t and "\ufffd" not in t


@pytest.mark.parametrize("path", ARTICLES, ids=lambda p: p.name)
def test_no_duplicated_paragraphs(path):
    paras = [p.strip() for p in body(path.read_text(encoding="utf-8")).split("\n\n") if len(p.strip()) >= 200]
    for i, p in enumerate(paras):
        for j, q in enumerate(paras):
            assert i == j or p not in q, f"{path.name}: paragraph {i} repeats inside {j}"


KNOWN_OCR = [
    ("lewis-wall-street-on-the-tundra-2009.md", "Anation"),
    ("lewis-wall-street-on-the-tundra-2009.md", "Agreat"),
    ("lewis-wall-street-on-the-tundra-2009.md", "first -names"),
    ("lewis-wall-street-on-the-tundra-2009.md", "allowed-back"),
    ("bamw-2010/01-the-deadly-choices-at-memorial.md", "Tnen"),
    ("bamw-2010/01-the-deadly-choices-at-memorial.md", "Eouisiana"),
    ("bamw-2010/03-marc-dreiers-crime-of-destiny.md", "}erome"),
    ("bamw-2010/04-the-last-abortion-doctor.md", "never he safe"),
    ("bamw-2010/04-the-last-abortion-doctor.md", "Vm sorry"),
    ("bamw-2010/04-the-last-abortion-doctor.md", "Jriend"),
    ("bamw-2010/05-the-cost-conundrum.md", "heaving money"),
    ("bamw-2010/05-the-cost-conundrum.md", "churriguerescc"),
    ("bamw-2010/06-a-death-in-texas.md", "found ation"),
    ("bamw-2010/07-vanish.md", "Manelio"),
    ("bamw-2010/08-out-west.md", "fisthght"),
    ("bamw-2010/11-bacon-the-other-white-heat.md", "myselt"),
    ("bamw-2010/12-in-defense-of-tourism.md", "Taj Mahai"),
    ("bamw-2010/17-obituary-columns-danny-la-rue-benson-william-safire.md", "Obituary Columns General Outfitters"),
    ("bamw-2010/17-obituary-columns-danny-la-rue-benson-william-safire.md", "London s Palace"),
    ("bamw-2010/17-obituary-columns-danny-la-rue-benson-william-safire.md", "built'into"),
    ("bamw-2010/17-obituary-columns-danny-la-rue-benson-william-safire.md", "tootball"),
    ("bamw-2010/17-obituary-columns-danny-la-rue-benson-william-safire.md", "Elis favorite word of ail"),
    ("bamw-2010/19-the-man-who-never-was.md", "A1 Davis"),
    ("bamw-2010/20-trial-by-fire.md", "Vascjuez"),
    ("bamw-2010/20-trial-by-fire.md", "fiashover"),
    ("bamw-2010/20-trial-by-fire.md", "Will ¬ ingham"),
]


@pytest.mark.parametrize("name,bad", KNOWN_OCR)
def test_known_ocr_errors_fixed(name, bad):
    assert bad not in (REFS / name).read_text(encoding="utf-8")
