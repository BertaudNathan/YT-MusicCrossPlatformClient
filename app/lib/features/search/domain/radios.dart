import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Radios de YouTube Music : des titres proches d'un titre ou d'un artiste
/// (US-HOME-02).
abstract interface class Radios {
  /// Titres de la radio de [seed], dans l'ordre de lecture et au moins un ;
  /// celle d'un titre commence par lui. [SearchFailure.notFound] s'il n'y en
  /// a pas.
  Future<Result<List<TrackResult>, SearchFailure>> from(
    CatalogId seed, {
    required String languageCode,
  });
}
