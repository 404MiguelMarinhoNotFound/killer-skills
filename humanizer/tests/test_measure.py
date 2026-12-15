import pytest

from measure import ai_words, allowance, genre_baselines, main, measure_text, render_baselines
from skill_sections import REFS, SKILL

WORDS = ("delve", "tapestry")


def test_not_x_but_y_rate():
    m = measure_text("This is not a tool but a mirror. It works.", WORDS)
    assert m.words == 10 and m.notxbuty_per_1k == pytest.approx(100.0)


def test_its_not_x_its_y_counted():
    m = measure_text("It's not a song, it's a statement.", WORDS)
    assert m.notxbuty_per_1k > 0


def test_runup_counts_sentence_initial_only():
    m = measure_text("Look, the plan works. Take a look, he said.", WORDS)
    assert m.runup_per_1k == pytest.approx(1000 / 9)


def test_ai_words_parsed_from_skill():
    w = ai_words(SKILL)
    assert {"delve", "tapestry", "gate", "gated", "gating"} <= set(w)
    assert not any("(" in x or "/" in x for x in w)


def test_ai_words_match_whole_words():
    m = measure_text("We delve. Delved is different.", WORDS)
    assert m.aiword_per_1k == pytest.approx(1000 / 5)


def test_short_para_share():
    m = measure_text("One line.\n\nThis paragraph has two sentences. Here is the second one.", WORDS)
    assert m.short_para_share == pytest.approx(0.5)


def test_sentence_stats():
    m = measure_text("One two three. One two three four five.", WORDS)
    assert (m.sent_len_mean, m.sent_len_sd) == (pytest.approx(4.0), pytest.approx(1.0))


def test_body_after_marker_and_captions_excluded():
    t = "Title words here.\n<!-- article -->\nReal text is here.\n\n*Caption:* photo of a man."
    assert measure_text(t, WORDS).words == 4


def test_headings_lists_tables_quotes_and_fences_excluded():
    t = "# Head\n\n- item one\n\n| a | b |\n\n> quoted words\n\n```\ncode words here\n```\n\nReal text."
    assert measure_text(t, WORDS).words == 2


def test_empty_text_is_all_zero():
    m = measure_text("", WORDS)
    assert m.words == 0 and m.notxbuty_per_1k == 0 and m.sent_len_mean == 0


def test_allowance():
    assert allowance(0.4, 200) == 1
    assert allowance(0.4, 5000) == 6
    assert allowance(0.0, 9000) == 1


def test_baselines_cover_every_genre_with_articles():
    b = genre_baselines(REFS, SKILL)
    assert "none" not in b and "technical-memo" in b and b["obituary"].words > 1000


def test_baselines_file_is_current():
    assert (REFS / "baselines.md").read_text(encoding="utf-8") == render_baselines(genre_baselines(REFS, SKILL))


def test_cli_draft_report(tmp_path, capsys):
    f = tmp_path / "draft.md"
    f.write_text("It is not a bug but a feature. Look, it ships.", encoding="utf-8")
    assert main([str(f), "--genre", "technical-memo"]) == 0
    out = capsys.readouterr().out
    assert "allowance" in out and "technical-memo" in out


def test_cli_unknown_genre(tmp_path, capsys):
    f = tmp_path / "d.md"
    f.write_text("Text.", encoding="utf-8")
    assert main([str(f), "--genre", "poetry"]) == 2
    assert "technical-memo" in capsys.readouterr().out


def test_cli_without_arguments_prints_usage(capsys):
    assert main([]) == 2
    assert "usage" in capsys.readouterr().out.lower()
