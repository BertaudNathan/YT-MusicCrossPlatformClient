import 'dart:async';

import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/edited_playlists.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_failure_mapper.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_mapper.dart';

/// Playlists lues sur l'appareil et synchronisées par
/// `GET /v1/playlists/{playlistId}`, avec le client HTTP authentifié
/// (US-PLAYLIST-06). Les modifications pas encore envoyées restent
/// appliquées (US-PLAYLIST-04).
final class HttpPlaylistRepository implements PlaylistRepository {
  new(this._dio, this._kept, this._clock, this._edits);

  /// Une playlist de 5 000 titres demande une centaine de pages au serveur.
  static const _timeout = Duration(minutes: 2);

  final Dio _dio;
  final KeptPlaylists _kept;
  final Clock _clock;
  final PlaylistEdits _edits;
  final _running =
      <LibraryId, Future<Result<PlaylistDetails, LibraryFailure>>>{};

  @override
  Stream<PlaylistDetails?> watch(LibraryId id) => _kept.watch(id);

  @override
  Future<bool> isRecent(LibraryId id, {required Duration within}) async {
    if (_running.containsKey(id)) return false;
    final kept = await _kept.watch(id).first;
    return kept != null && kept.isRecent(_clock.now(), within: within);
  }

  @override
  Future<Result<PlaylistDetails, LibraryFailure>> sync(LibraryId id) =>
      _running[id] ??= _sync(id).whenComplete(() {
        unawaited(_running.remove(id));
      });

  Future<Result<PlaylistDetails, LibraryFailure>> _sync(LibraryId id) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        '/v1/playlists/${Uri.encodeComponent(id.value)}',
        options: Options(receiveTimeout: _timeout),
      );
    } on DioException catch (error) {
      final failure = libraryFailureOf(error);
      if (failure == LibraryFailure.notFound) await _kept.forget(id);
      return Err(failure);
    }
    final details = playlistDetailsFrom(response.data, syncedAt: _clock.now());
    if (details == null || details.playlist.id != id) {
      return const Err(LibraryFailure.unexpected);
    }
    return await _keep(details);
  }

  /// Une playlist supprimée sur l'appareil ne revient pas en attendant
  /// l'envoi de sa suppression.
  Future<Result<PlaylistDetails, LibraryFailure>> _keep(
    PlaylistDetails synced,
  ) async {
    final details = synced.edited(await _edits.pending());
    if (details == null) {
      await _kept.forget(synced.playlist.id);
      return const Err(LibraryFailure.notFound);
    }
    await _kept.keep(details);
    return Success(details);
  }
}
