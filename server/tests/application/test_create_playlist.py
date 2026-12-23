from tests.fakes import FakePlaylistWriter
from ytmusic_server.application.create_playlist import CreatePlaylist
from ytmusic_server.domain.account import TokenRejected
from ytmusic_server.domain.library import LibraryPlaylist
from ytmusic_server.domain.playlist_edits import PlaylistDraft, PlaylistRefused

_DRAFT = PlaylistDraft(title="Road trip", description="", visibility="private")
_CREATED = LibraryPlaylist("PLGfGJFH5ltY8xQ3", "Road trip", 0, "private")
_KEY = "3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b1c"
_OTHER_KEY = "5a1c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b1c"


class _Clock:
    def __init__(self) -> None:
        self.now = 1000.0

    def __call__(self) -> float:
        return self.now


def test_should_create_the_playlist_for_the_token_owner() -> None:
    writer = FakePlaylistWriter(created=_CREATED)

    assert CreatePlaylist(writer, _Clock())("ya29.t", _KEY, _DRAFT) == _CREATED
    assert writer.created_for == [("ya29.t", _DRAFT)]


def test_should_not_create_twice_for_the_same_key() -> None:
    writer = FakePlaylistWriter(created=_CREATED)
    create = CreatePlaylist(writer, _Clock())

    create("ya29.t", _KEY, _DRAFT)

    assert create("ya29.refreshed", _KEY, _DRAFT) == _CREATED
    assert len(writer.created_for) == 1
    create("ya29.t", _OTHER_KEY, _DRAFT)
    assert len(writer.created_for) == 2


def test_should_forget_a_key_after_a_day() -> None:
    writer = FakePlaylistWriter(created=_CREATED)
    clock = _Clock()
    create = CreatePlaylist(writer, clock)
    create("ya29.t", _KEY, _DRAFT)

    clock.now += 24 * 3600 + 1
    create("ya29.t", _KEY, _DRAFT)

    assert len(writer.created_for) == 2


def test_should_keep_a_bounded_number_of_keys() -> None:
    writer = FakePlaylistWriter(created=_CREATED)
    create = CreatePlaylist(writer, _Clock(), max_keys=2)
    keys = [f"{n}f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b1c" for n in range(3)]
    for key in keys:
        create("ya29.t", key, _DRAFT)

    create("ya29.t", keys[0], _DRAFT)

    assert len(writer.created_for) == 4


def test_should_not_remember_a_failure() -> None:
    for outcome in (TokenRejected(), PlaylistRefused()):
        writer = FakePlaylistWriter(created=outcome)
        create = CreatePlaylist(writer, _Clock())

        assert create("ya29.t", _KEY, _DRAFT) == outcome
        create("ya29.t", _KEY, _DRAFT)
        assert len(writer.created_for) == 2
