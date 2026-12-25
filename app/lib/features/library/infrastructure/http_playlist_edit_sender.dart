import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/send_outcomes.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_image_upload.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_draft_payload.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_track_payload.dart';

/// Envoie une playlist modifiée (`PUT /v1/playlists/{id}`, puis sa nouvelle
/// image) ou supprimée (`DELETE`), ou un titre ajouté, retiré (`PUT` et
/// `DELETE /v1/playlists/{id}/tracks/{videoId}`) ou déplacé (`…/position`). Les rejouer ne change rien.
final class HttpPlaylistEditSender implements ChangeSender {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<SendOutcome> send(PendingChange change) async =>
      switch (playlistEditOf(change)) {
        final PlaylistUpdate update => await _update(update),
        final PlaylistDeletion deletion => await _delete(deletion),
        final PlaylistAddition addition => await _add(addition),
        final PlaylistRemoval removal => await _remove(removal),
        final PlaylistMove move => await _move(move),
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
    try {
      await _dio.put<void>(_pathOf(addition));
    } on DioException catch (error) {
      return sendOutcomeOf(error);
    }
    return SendOutcome.sent;
  }

  Future<SendOutcome> _remove(PlaylistRemoval removal) async {
    try {
      await _dio.delete<void>(
        _pathOf(removal),
        queryParameters: switch (removal.track.rowId) {
          final row? => {'itemId': row.value},
          null => {if (removal.keep > 0) 'keep': removal.keep},
        },
      );
    } on DioException catch (error) {
      // Le titre ou la playlist n'existe plus : rien de plus à retirer.
      if (error.response?.statusCode == 404) return SendOutcome.sent;
      return sendOutcomeOf(error);
    }
    return SendOutcome.sent;
  }

  Future<SendOutcome> _move(PlaylistMove move) async {
    try {
      await _dio.put<void>(
        '${_pathOf(move)}/position',
        data: {
          'itemId': ?move.track.rowId?.value,
          'after': playlistRowJson(move.after),
        },
      );
    } on DioException catch (error) {
      return sendOutcomeOf(error);
    }
    return SendOutcome.sent;
  }

  static String _pathOf(PlaylistTrackEdit edit) =>
      '/v1/playlists/${edit.id.value}/tracks/${edit.track.id.value}';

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
