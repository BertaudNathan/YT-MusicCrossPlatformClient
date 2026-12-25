import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/send_outcomes.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_image_upload.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_draft_payload.dart';

/// Envoie une playlist modifiée (`PUT /v1/playlists/{id}`, puis sa nouvelle
/// image) ou supprimée (`DELETE`), ou un titre ajouté
/// (`PUT /v1/playlists/{id}/tracks/{videoId}`). Les rejouer ne change rien.
final class HttpPlaylistEditSender implements ChangeSender {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<SendOutcome> send(PendingChange change) async =>
      switch (playlistEditOf(change)) {
        final PlaylistUpdate update => await _update(update),
        final PlaylistDeletion deletion => await _delete(deletion),
        final PlaylistAddition addition => await _add(addition),
        null => SendOutcome.rejected,
      };

  Future<SendOutcome> _update(PlaylistUpdate update) async {
    try {
      await _dio.put<void>(
        '/v1/playlists/${update.id.value}',
        data: playlistDraftBody(update.draft),
      );
    } on DioException catch (error) {
      return sendOutcomeOf(error);
    }
    final image = update.draft.image;
    if (image == null) return SendOutcome.sent;
    return await sendPlaylistImage(_dio, update.id, image);
  }

  Future<SendOutcome> _add(PlaylistAddition addition) async {
    final playlist = addition.id.value;
    try {
      await _dio.put<void>(
        '/v1/playlists/$playlist/tracks/${addition.track.id.value}',
      );
    } on DioException catch (error) {
      return sendOutcomeOf(error);
    }
    return SendOutcome.sent;
  }

  Future<SendOutcome> _delete(PlaylistDeletion deletion) async {
    try {
      await _dio.delete<void>('/v1/playlists/${deletion.id.value}');
    } on DioException catch (error) {
      // Déjà supprimée : rien de plus à faire.
      if (error.response?.statusCode == 404) return SendOutcome.sent;
      return sendOutcomeOf(error);
    }
    return SendOutcome.sent;
  }
}
