import 'package:ytmusic_client/core/domain/failure.dart';

/// Raisons pour lesquelles un titre ne se lit pas, traduites dans la
/// présentation.
final class PlaybackFailure extends Failure {
  const new _(super.code);

  /// Identifiant de titre mal formé.
  static const invalidTrack = PlaybackFailure._('playback_invalid_track');

  /// Titre retiré, privé ou bloqué dans le pays.
  static const unavailable = PlaybackFailure._('playback_unavailable');

  /// Réseau absent : un titre non téléchargé exige le réseau (offline.md).
  static const offline = PlaybackFailure._('playback_offline');

  /// YouTube refuse le serveur pour un moment : aucun titre ne passerait
  /// (ADR 0041).
  static const blocked = PlaybackFailure._('playback_blocked');

  /// Lecture impossible sur cette plateforme (web, ADR 0011).
  static const unsupported = PlaybackFailure._('playback_unsupported');

  /// Flux illisible ou erreur imprévue.
  static const unexpected = PlaybackFailure._('playback_unexpected');
}
