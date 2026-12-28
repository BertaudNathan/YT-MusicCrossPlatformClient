import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';

/// Titre écouté, tel qu'il était au moment de l'écoute.
@immutable
final class ListenedTrack {
  const new({required this.id, required this.title, required this.artists});

  final ListenedTrackId id;
  final String title;

  /// Artistes crédités : nom, et page quand elle est connue.
  final List<Credit> artists;
}

/// Une écoute (US-STATS-02). Rien d'autre n'est retenu : ni appareil, ni
/// lieu, ni compte (stats.md).
@immutable
final class ListeningEvent {
  const new({
    required this.id,
    required this.track,
    required this.startedAt,
    required this.utcOffset,
    required this.listened,
    required this.qualified,
  });

  final ListeningEventId id;
  final ListenedTrack track;

  /// Début de l'écoute, en UTC.
  final DateTime startedAt;

  /// Décalage de l'heure locale à ce moment-là.
  final Duration utcOffset;

  /// Temps réellement entendu, sans les pauses ni les passages sautés.
  final Duration listened;

  /// Écoute qui compte (`QualifiedPlay`), voir [isQualifiedPlay].
  final bool qualified;

  /// Année civile là où l'écoute a commencé.
  int get year => startedAt.add(utcOffset).year;
}

const _qualifying = Duration(seconds: 30);

/// Les positions arrivent par à-coups : la toute fin d'un titre peut manquer.
const _endTolerance = Duration(seconds: 1);

/// Vrai si [listened] suffit pour compter : 30 secondes, ou le titre entier
/// quand sa [duration] est plus courte.
bool isQualifiedPlay(Duration listened, {Duration? duration}) {
  if (listened >= _qualifying) return true;
  if (duration == null || listened <= Duration.zero) return false;
  return duration < _qualifying && listened >= duration - _endTolerance;
}
