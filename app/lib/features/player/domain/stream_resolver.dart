import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Où lire l'audio d'un titre : l'adresse du serveur et les en-têtes à
/// envoyer, dont le jeton d'accès (ADR 0011). Jamais affichée ni journalisée.
final class StreamSource {
  const new({required this.uri, required this.headers});

  final Uri uri;
  final Map<String, String> headers;

  @override
  String toString() => 'StreamSource(<expurgé>)';
}

/// Donne la source audio d'un titre (ADR 0011). Elle porte un jeton qui
/// expire : jamais conservée ni journalisée.
abstract interface class StreamResolver {
  Future<Result<StreamSource, PlaybackFailure>> resolve(TrackId track);

  /// Prépare d'avance [tracks], par priorité, pour les lire sans attendre ;
  /// oublie les autres.
  void keepReady(List<TrackId> tracks);
}
