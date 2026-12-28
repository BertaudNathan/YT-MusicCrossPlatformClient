import 'package:ytmusic_client/features/player/application/playback_session.dart';

/// Déplacements dans le titre en cours et retour au précédent.
extension TrackNavigation on PlaybackSession {
  /// Au-delà, « précédent » revient au début du titre au lieu de changer.
  static const restartAfter = Duration(seconds: 3);

  /// Avance (ou recule si [offset] est négatif) dans le titre en cours, sans
  /// sortir du titre.
  Future<void> seekBy(Duration offset) async {
    if (state.track == null) return;
    var target = state.position + offset;
    final duration = state.duration;
    if (duration != null && target > duration) target = duration;
    if (target < Duration.zero) target = Duration.zero;
    await seek(target);
  }

  /// Titre suivant, s'il y en a un ; hors connexion, le suivant gardé sur
  /// l'appareil.
  Future<void> next() async {
    final next = nextQueue;
    if (next != null) await jumpTo(next.index);
  }

  /// Titre précédent, ou début du titre en cours passé ses premières
  /// secondes (ou au premier titre).
  Future<void> previous() async {
    final previous = previousQueue;
    if (previous == null || state.position > restartAfter) {
      await seek(Duration.zero);
      return;
    }
    await jumpTo(previous.index);
  }
}
