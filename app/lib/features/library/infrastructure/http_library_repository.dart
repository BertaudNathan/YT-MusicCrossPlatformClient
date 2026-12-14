import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_failure_mapper.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_mapper.dart';

/// Bibliothèque lue sur l'appareil et synchronisée par `GET /v1/library`,
/// avec le client HTTP authentifié (US-LIBRARY-01, US-OFFLINE-01).
final class HttpLibraryRepository implements LibraryRepository {
  const new(this._dio, this._kept, this._clock);

  final Dio _dio;
  final KeptLibrary _kept;
  final Clock _clock;

  @override
  Stream<Library?> watch() => _kept.watch();

  @override
  Future<Result<Library, LibraryFailure>> sync() async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>('/v1/library');
    } on DioException catch (error) {
      return Err(libraryFailureOf(error));
    }
    final library = libraryFrom(response.data, syncedAt: _clock.now());
    if (library == null) return const Err(LibraryFailure.unexpected);
    await _kept.keep(library);
    return Success(library);
  }
}
