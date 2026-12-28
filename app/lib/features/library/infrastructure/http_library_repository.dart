import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/edited_playlists.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_failure_mapper.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_mapper.dart';

/// Bibliothèque lue sur l'appareil et synchronisée par `GET /v1/library`,
/// avec le client HTTP authentifié (US-LIBRARY-01, US-OFFLINE-01). Les titres
/// aimés ou plus aimés (US-LIBRARY-02) et les playlists modifiées
/// (US-PLAYLIST-04) pas encore envoyés restent appliqués.
final class HttpLibraryRepository implements LibraryRepository {
  const new(
    this._dio,
    this._kept,
    this._clock, {
    required this._ratings,
    required this._edits,
  });

  final Dio _dio;
  final KeptLibrary _kept;
  final Clock _clock;
  final TrackRatings _ratings;
  final PlaylistEdits _edits;

  /// 5 000 titres aimés demandent une centaine de pages au serveur, lues
  /// l'une après l'autre (ADR 0018).
  static const _timeout = Duration(minutes: 2);

  @override
  Stream<Library?> watch() => _kept.watch();

  @override
  Future<Result<Library, LibraryFailure>> sync() async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        '/v1/library',
        options: Options(receiveTimeout: _timeout),
      );
    } on DioException catch (error) {
      return Err(libraryFailureOf(error));
    }
    final synced = libraryFrom(response.data, syncedAt: _clock.now());
    if (synced == null) return const Err(LibraryFailure.unexpected);
    final library = synced
        .rated(await _ratings.pending())
        .edited(await _edits.pending());
    await _kept.keep(library);
    return Success(library);
  }
}
