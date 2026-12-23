import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/send_outcomes.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_creations.dart';

/// Envoie une playlist créée sur l'appareil (`POST /v1/library/playlists`,
/// avec sa clé en `Idempotency-Key`), puis son image
/// (`PUT /v1/playlists/{id}/image`). Un rejeu renvoie la même playlist :
/// l'envoi recommence entier si l'image échoue pour le moment. La playlist
/// créée est gardée tout de suite dans la bibliothèque de l'appareil, et son
/// image avec elle, que YouTube l'accepte ou non.
final class HttpPlaylistCreationSender implements ChangeSender {
  const new(this._dio, this._kept, this._images);

  final Dio _dio;
  final KeptLibrary _kept;
  final KeptPlaylistImages _images;

  @override
  Future<SendOutcome> send(PendingChange change) async {
    final pending = pendingPlaylistOf(change);
    if (pending == null) return SendOutcome.rejected;
    final LibraryPlaylist? created;
    try {
      created = await _create(pending);
    } on DioException catch (error) {
      return sendOutcomeOf(error);
    }
    // Créée, mais illisible : un rejeu ne la lirait pas mieux.
    if (created == null) return SendOutcome.rejected;
    await _keep(created);
    final image = pending.draft.image;
    if (image == null) return SendOutcome.sent;
    await _images.keep(created.id, image);
    return await _sendImage(created, image);
  }

  Future<LibraryPlaylist?> _create(PendingPlaylist pending) async {
    final draft = pending.draft;
    final response = await _dio.post<Object?>(
      '/v1/library/playlists',
      data: {
        'title': draft.title.value,
        'description': draft.description.value,
        'visibility': draft.visibility.name,
      },
      options: Options(headers: {'Idempotency-Key': pending.key}),
    );
    return libraryPlaylistFrom(response.data);
  }

  Future<void> _keep(LibraryPlaylist created) async {
    final library = await _kept.watch().first;
    if (library == null) return;
    await _kept.keep(
      Library(
        syncedAt: library.syncedAt,
        playlists: [
          created,
          ...library.playlists.where((p) => p.id != created.id),
        ],
        likedTracks: library.likedTracks,
      ),
    );
  }

  /// Une image refusée n'empêche pas la playlist d'exister : elle n'est plus
  /// envoyée, mais reste montrée sur l'appareil.
  Future<SendOutcome> _sendImage(
    LibraryPlaylist playlist,
    PlaylistImage image,
  ) async {
    try {
      await _dio.put<void>(
        '/v1/playlists/${playlist.id.value}/image',
        data: image.bytes,
        options: Options(contentType: image.mimeType),
      );
    } on DioException catch (error) {
      final outcome = sendOutcomeOf(error);
      return outcome == SendOutcome.rejected ? SendOutcome.sent : outcome;
    }
    return SendOutcome.sent;
  }
}
