import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/radios.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/catalog_failure.dart';
import 'package:ytmusic_client/features/search/infrastructure/search_result_mapper.dart';

/// Radios par `GET /v1/tracks/{videoId}/radio` et
/// `GET /v1/artists/{artistId}/radio`, avec le client HTTP authentifié.
final class HttpRadios implements Radios {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<Result<List<TrackResult>, SearchFailure>> from(
    CatalogId seed, {
    required String languageCode,
  }) async {
    final collection = switch (seed.kind) {
      CatalogKind.track => 'tracks',
      CatalogKind.artist => 'artists',
      CatalogKind.album || CatalogKind.playlist => null,
    };
    if (collection == null) return const Err(SearchFailure.notFound);
    try {
      // Identifiant validé (CatalogId) : chemin sans injection.
      final response = await _dio.get<Object?>(
        '/v1/$collection/${seed.value}/radio',
        options: Options(headers: {'Accept-Language': languageCode}),
      );
      return _tracksFrom(response.data);
    } on DioException catch (error) {
      return Err(catalogFailureOf(error));
    }
  }
}

/// Titres valides de `Radio` (docs/api/openapi.json).
Result<List<TrackResult>, SearchFailure> _tracksFrom(Object? body) {
  if (body case {'tracks': final List<Object?> raw}) {
    final tracks = [
      for (final item in raw)
        if (catalogResultFrom(item) case final TrackResult track) track,
    ];
    return tracks.isEmpty ? const Err(SearchFailure.notFound) : Success(tracks);
  }
  return const Err(SearchFailure.unexpected);
}
