"""Text normalization shared by the kept-case checks and the eval scorer."""
import re

CURLY = str.maketrans({"\u2018": "'", "\u2019": "'", "\u201c": '"', "\u201d": '"'})


def normalize(text: str) -> str:
    text = text.translate(CURLY).casefold().replace("'", "")
    text = re.sub(r"[^\w\s]", " ", text)
    return " ".join(text.split())


def shingles(text: str, n: int = 8) -> set[tuple[str, ...]]:
    tokens = normalize(text).split()
    return {tuple(tokens[i:i + n]) for i in range(len(tokens) - n + 1)}
