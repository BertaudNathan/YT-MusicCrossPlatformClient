"""Cas d'usage : changer l'image d'une playlist du compte qui présente un jeton
(US-PLAYLIST-01 et 04). Idempotent : l'image envoyée remplace la précédente."""

from ytmusic_server.domain.playlist_edits import ImageOutcome, PlaylistImage, PlaylistWriter


class SetPlaylistImage:
    def __init__(self, writer: PlaylistWriter) -> None:
        self._writer = writer

    def __call__(self, access_token: str, playlist_id: str, image: PlaylistImage) -> ImageOutcome:
        return self._writer.set_image(access_token, playlist_id, image)
