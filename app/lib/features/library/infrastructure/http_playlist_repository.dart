import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_failure_mapper.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_mapper.dart';

/// Playlists lues sur l'appareil et synchronisées par
/// `GET /v1/playlists/{playlistId}`, avec le client HTTP authentifié
/// (US-PLAYLIST-06).
final class HttpPlaylistRepository implements PlaylistRepository {
  const new(this._dio, this._kept, this._clock);

  final Dio _dio;
  final KeptPlaylists _kept;
  final Clock _clock;

  @override
  Stream<PlaylistDetails?> watch(LibraryId id) => _kept.watch(id);

  @override
  Future<Result<PlaylistDetails, LibraryFailure>> sync(LibraryId id) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        '/v1/playlists/${Uri.encodeComponent(id.value)}',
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
    await _kept.keep(details);
    return Success(details);
  }
}
