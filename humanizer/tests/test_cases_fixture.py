import json
from collections import Counter

import pytest

from skill_sections import REFS, ROOT
from textnorm import normalize

CASES = json.loads((ROOT / "tests" / "fixtures" / "cases.json").read_text(encoding="utf-8"))


def test_ids_unique_and_kinds_counted():
    assert len({c["id"] for c in CASES}) == len(CASES)
    assert Counter(c["kind"] for c in CASES) == {"kept": 10, "default": 5, "ai": 3, "sample": 1, "reply": 1}


def test_kept_sections_covered():
    assert {c["section"] for c in CASES if c["kind"] == "kept"} == {1, 2, 3, 4, 5, 6, 7, 13, 17, 23}


@pytest.mark.parametrize("case", CASES, ids=lambda c: c["id"])
def test_spans_and_facts_present_in_text(case):
    t = normalize(case["text"])
    for span in case["must_keep"] + case["must_remove"] + case["facts"]:
        assert normalize(span) in t, span


@pytest.mark.parametrize("case", CASES, ids=lambda c: c["id"])
def test_every_case_scores_something(case):
    assert case["must_keep"] or case["must_remove"]
    assert case["facts"]


@pytest.mark.parametrize("case", [c for c in CASES if c["source"]], ids=lambda c: c["id"])
def test_sources_exist(case):
    file, _, rng = case["source"].partition(":")
    a, b = map(int, rng.split("-"))
    assert (REFS / file).exists() and a <= b


def test_only_sample_case_has_sample():
    assert all((c["sample"] is not None) == (c["kind"] == "sample") for c in CASES)


@pytest.mark.parametrize("case", [c for c in CASES if c["kind"] in ("kept", "default")], ids=lambda c: c["id"])
def test_human_passages_are_a_testable_length(case):
    assert 100 <= len(case["text"].split()) <= 260
