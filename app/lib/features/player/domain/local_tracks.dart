import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Titres gardés sur l'appareil, lisibles sans réseau (US-OFFLINE-02).
abstract interface class LocalTracks {
  /// Titres lisibles en ce moment.
  Set<TrackId> get available;

  /// Audio d'un titre de [available], ou `null` si son fichier manque ou a
  /// été modifié.
  Future<LocalAudio?> audioOf(TrackId track);
}
