"""Cas d'usage : modifier ou supprimer une playlist du compte qui présente un jeton
(US-PLAYLIST-04, ADR 0023). Rejouer une modification ne change rien ; une playlist déjà
supprimée est introuvable."""

from ytmusic_server.domain.playlist_edits import EditOutcome, PlaylistDraft, PlaylistWriter


class UpdatePlaylist:
    def __init__(self, writer: PlaylistWriter) -> None:
        self._writer = writer

    def __call__(self, access_token: str, playlist_id: str, draft: PlaylistDraft) -> EditOutcome:
        return self._writer.update(access_token, playlist_id, draft)


class DeletePlaylist:
    def __init__(self, writer: PlaylistWriter) -> None:
        self._writer = writer

    def __call__(self, access_token: str, playlist_id: str) -> EditOutcome:
        return self._writer.delete(access_token, playlist_id)
