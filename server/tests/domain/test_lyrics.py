from ytmusic_server.domain.lyrics import (
    MAX_LINE_LENGTH,
    MAX_LYRICS_LINES,
    Lyrics,
    LyricsLine,
)


def _texts(*texts: str) -> list[str] | None:
    lyrics = Lyrics.of([LyricsLine(text) for text in texts], None)
    return None if lyrics is None else [line.text for line in lyrics.lines]


def test_should_keep_one_blank_line_between_verses() -> None:
    assert _texts("", "One", " ", "", "Two", "") == ["One", "", "Two"]


def test_should_be_nothing_without_a_word() -> None:
    assert _texts() is None
    assert _texts("", "♪", "...") is None


def test_should_bound_what_it_keeps() -> None:
    texts = _texts(*["a" * (MAX_LINE_LENGTH + 1)] * (MAX_LYRICS_LINES + 1))

    assert texts == ["a" * MAX_LINE_LENGTH] * MAX_LYRICS_LINES


def test_should_be_timed_as_a_whole_or_not_at_all() -> None:
    lyrics = Lyrics.of([LyricsLine("One", 10), LyricsLine("Two")], None)

    assert lyrics == Lyrics((LyricsLine("One"), LyricsLine("Two")), None)
