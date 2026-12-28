"""Cas d'usage : ajouter un titre à une playlist du compte qui présente un jeton
(US-PLAYLIST-02, ADR 0024), l'en retirer ou l'y déplacer (US-PLAYLIST-03, ADR 0025). Les rejouer
ne change rien."""

from ytmusic_server.domain.playlist_edits import EditOutcome, PlaylistRow, PlaylistTracks


class AddPlaylistTrack:
    def __init__(self, tracks: PlaylistTracks) -> None:
        self._tracks = tracks

    def __call__(self, access_token: str, playlist_id: str, video_id: str) -> EditOutcome:
        return self._tracks.add(access_token, playlist_id, video_id)


class RemovePlaylistTrack:
    def __init__(self, tracks: PlaylistTracks) -> None:
        self._tracks = tracks

    def __call__(
        self, access_token: str, playlist_id: str, row: PlaylistRow, *, keep: int
    ) -> EditOutcome:
        return self._tracks.remove(access_token, playlist_id, row, keep=keep)


class MovePlaylistTrack:
    def __init__(self, tracks: PlaylistTracks) -> None:
        self._tracks = tracks

    def __call__(
        self, access_token: str, playlist_id: str, row: PlaylistRow, *, after: PlaylistRow | None
    ) -> EditOutcome:
        return self._tracks.move(access_token, playlist_id, row, after=after)
