import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// Ce que montrent les contrôles du système (écran verrouillé, notification,
/// fenêtre média de Windows) : le titre en cours et l'état de la lecture.
@immutable
final class NowPlaying {
  const new({
    required this.track,
    required this.playing,
    required this.loading,
    required this.position,
    required this.duration,
    required this.hasNext,
    this.shuffled = false,
  });

  final QueuedTrack track;
  final bool playing;
  final bool loading;

  /// Position au moment de l'envoi : le système la fait avancer seul pendant
  /// la lecture.
  final Duration position;
  final Duration? duration;

  /// « Titre suivant » proposé.
  final bool hasNext;

  /// Lecture aléatoire activée.
  final bool shuffled;

  /// Même affichage, à la position près.
  bool looksLike(NowPlaying other) =>
      identical(track, other.track) &&
      playing == other.playing &&
      loading == other.loading &&
      duration == other.duration &&
      hasNext == other.hasNext &&
      shuffled == other.shuffled;
}

/// Commande reçue des contrôles du système (bouton, casque, touche média).
@immutable
sealed class MediaCommand {
  const new();
}

final class PlayCommand extends MediaCommand {
  const new();
}

final class PauseCommand extends MediaCommand {
  const new();
}

final class NextCommand extends MediaCommand {
  const new();
}

final class PreviousCommand extends MediaCommand {
  const new();
}

/// Le système demande l'arrêt (notification balayée, casque débranché).
final class StopCommand extends MediaCommand {
  const new();
}

/// Active ou coupe la lecture aléatoire.
final class ShuffleCommand extends MediaCommand {
  const new();
}

/// « J'aime » sur le titre en cours.
final class LikeCommand extends MediaCommand {
  const new();
}

final class SeekCommand extends MediaCommand {
  const new(this.position);

  final Duration position;
}

/// Contrôles média du système (US-PLAYER-02).
abstract interface class SystemMediaControls {
  /// Commandes de l'utilisateur, hors de l'app.
  Stream<MediaCommand> get commands;

  /// Montre [nowPlaying].
  void show(NowPlaying nowPlaying);

  /// Retire les contrôles : plus rien n'est en lecture.
  void clear();
}
