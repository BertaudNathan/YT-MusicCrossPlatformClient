import 'dart:typed_data';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Audio d'un titre, prêt à lire : relayé par le serveur ou gardé sur
/// l'appareil.
sealed class PlayableAudio;

/// Audio gardé sur l'appareil (US-OFFLINE-02), déchiffré au fil de la
/// lecture.
abstract interface class LocalAudio implements PlayableAudio {
  /// Octets d'audio.
  int get length;

  /// Type MIME.
  String get contentType;

  /// Octets de [start] compris à [end] exclu ; finit en erreur si le fichier
  /// a été modifié.
  Stream<Uint8List> read(int start, int end);
}

/// Où lire l'audio d'un titre : l'adresse du serveur et les en-têtes à
/// envoyer, dont le jeton d'accès (ADR 0011). Jamais affichée ni journalisée.
final class StreamSource implements PlayableAudio {
  const new({required this.uri, required this.headers});

  final Uri uri;
  final Map<String, String> headers;

  @override
  String toString() => 'StreamSource(<expurgé>)';
}

/// Donne la source audio d'un titre (ADR 0011). Elle porte un jeton qui
/// expire : jamais conservée ni journalisée.
abstract interface class StreamResolver {
  Future<Result<PlayableAudio, PlaybackFailure>> resolve(TrackId track);

  /// Vrai si [track] est gardé sur l'appareil : lisible sans réseau.
  bool isKept(TrackId track);

  /// Faux si [track] est hors d'atteinte pour l'instant : hors connexion et
  /// pas gardé sur l'appareil.
  bool canPlay(TrackId track);

  /// Prépare d'avance [tracks], par priorité, pour les lire sans attendre ;
  /// oublie les autres.
  void keepReady(List<TrackId> tracks);
}
