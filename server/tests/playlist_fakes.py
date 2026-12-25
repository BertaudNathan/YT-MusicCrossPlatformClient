"""Écritures factices des titres d'une playlist."""

from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.playlist_edits import EditOutcome, PlaylistEdited

_EDITED = PlaylistEdited()


class FakePlaylistTracks:
    """Renvoie `outcome`, ou lève s'il vaut None, et note les demandes."""

    def __init__(self, outcome: EditOutcome | None = _EDITED) -> None:
        self._outcome = outcome
        self.asked: list[tuple[object, ...]] = []

    def add(self, access_token: str, playlist_id: str, video_id: str) -> EditOutcome:
        return self._note("add", access_token, playlist_id, video_id)

    def remove(
        self, access_token: str, playlist_id: str, video_id: str, *, keep: int
    ) -> EditOutcome:
        return self._note("remove", access_token, playlist_id, video_id, keep)

    def move(
        self, access_token: str, playlist_id: str, video_id: str, *, after: str | None
    ) -> EditOutcome:
        return self._note("move", access_token, playlist_id, video_id, after)

    def _note(self, *asked: object) -> EditOutcome:
        self.asked.append(asked)
        if self._outcome is None:
            raise OAuthUnavailableError("YouTube unreachable")
        return self._outcome
