from textnorm import normalize, shingles


def test_normalize():
    assert normalize("Don’t  STOP, “now”!") == "dont stop now"


def test_normalize_splits_words_joined_by_punctuation():
    assert normalize("profit\u2014and it/or") == "profit and it or"


def test_shingles():
    assert len(shingles("a b c d e f g h i", 8)) == 2


def test_shingles_short_text_is_empty():
    assert shingles("a b c", 8) == set()
