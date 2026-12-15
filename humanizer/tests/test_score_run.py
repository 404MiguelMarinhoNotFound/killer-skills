import json

from score_run import main, reference_text, score_case, score_dir, summarize, write_inputs
from skill_sections import REFS

CASE = {"id": "k1", "kind": "kept", "section": 1, "genre": "criticism",
        "source": "ebert-great-movie-the-godfather.md:15-19", "sample": None,
        "text": "the favor is not violence but a wish to spare his wife. Don Vito asks.",
        "must_keep": ["the favor is not violence"], "must_remove": [], "facts": ["Don Vito"]}


def test_kept_span_survives_punctuation_changes():
    assert score_case(CASE, "The favor is not violence, but... Don Vito asks.", "").kept == 1.0


def test_kept_span_lost():
    assert score_case(CASE, "Don Vito asks for mercy.", "").kept == 0.0


def test_removed_span_and_facts():
    case = {**CASE, "must_keep": [], "must_remove": ["Let me explain"], "facts": ["Don Vito", "1972"]}
    s = score_case(case, "Don Vito asks.", "")
    assert (s.kept, s.removed, s.facts) == (1.0, 1.0, 0.5)


def test_copy_detected_from_reference():
    ref = "one two three four five six seven eight nine ten"
    assert score_case(CASE, "Don Vito says one two three four five six seven eight.", ref).copied


def test_copy_ignores_text_present_in_input():
    ref = "the favor is not violence but a wish to spare his wife"
    assert not score_case(CASE, CASE["text"], ref).copied


def test_copy_ignores_sample_text():
    case = {**CASE, "sample": "alpha beta gamma delta epsilon zeta eta theta"}
    ref = "alpha beta gamma delta epsilon zeta eta theta"
    assert not score_case(case, "alpha beta gamma delta epsilon zeta eta theta. Don Vito.", ref).copied


def test_reference_for_kept_case_includes_source_and_genre_primary():
    ref = reference_text(CASE, REFS)
    assert "Rosebud" not in ref
    assert "Johnny Fontane" in ref


def test_reference_for_ai_case_skips_its_fact_source():
    case = {**CASE, "kind": "ai", "genre": "obituary", "source": "fox-death-becomes-her-nyt-obituaries.md:55-59"}
    assert reference_text(case, REFS) == ""


def test_reference_for_ai_case_uses_a_different_primary():
    case = {**CASE, "kind": "sample", "genre": "narrative-feature", "source": "bamw-2010/19-the-man-who-never-was.md:75-77"}
    ref = reference_text(case, REFS)
    assert "banana plant" in ref and "Balboa Boulevard" not in ref


def _write_run(tmp_path, outputs):
    cases = tmp_path / "cases.json"
    cases.write_text(json.dumps([CASE]), encoding="utf-8")
    for rep, text in enumerate(outputs):
        (tmp_path / f"k1.r{rep}.txt").write_text(text, encoding="utf-8")
    return cases


def test_score_dir_and_summarize(tmp_path):
    cases = _write_run(tmp_path, ["The favor is not violence. Don Vito.", "Don Vito."])
    summary = summarize(score_dir(tmp_path, cases, REFS))
    assert summary["k1"]["kept"] == 0.5 and summary["k1"]["reps_keeping"] == 1 and summary["k1"]["copied_any"] == 0


def test_write_inputs_writes_text_and_sample_only(tmp_path):
    cases = tmp_path / "cases.json"
    cases.write_text(json.dumps([CASE, {**CASE, "id": "s1", "sample": "Sample words."}]), encoding="utf-8")
    written = write_inputs(cases, tmp_path / "inputs")
    assert sorted(p.name for p in written) == ["k1.txt", "s1.sample.txt", "s1.txt"]
    text = (tmp_path / "inputs" / "k1.txt").read_text(encoding="utf-8")
    assert text == CASE["text"] and "must_keep" not in text


def test_main_writes_summary(tmp_path, capsys):
    cases = _write_run(tmp_path, ["The favor is not violence. Don Vito."])
    assert main([str(tmp_path), "--cases", str(cases)]) == 0
    assert json.loads((tmp_path / "summary.json").read_text(encoding="utf-8"))["k1"]["kept"] == 1.0
    assert "k1" in capsys.readouterr().out
