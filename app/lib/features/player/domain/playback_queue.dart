import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// File de lecture : des titres et celui en cours. Immuable ; avancer donne
/// une nouvelle file.
@immutable
final class PlaybackQueue {
  const new _(this.tracks, this.index);

  /// Titres suivants préparés d'avance.
  static const readyAhead = 10;

  /// Titres précédents gardés prêts, pour revenir en arrière sans attendre.
  static const readyBehind = 2;

  /// File de [tracks] commençant au titre [index] ; `null` si la liste est
  /// vide ou l'index hors de la liste.
  static PlaybackQueue? startingAt(List<QueuedTrack> tracks, int index) {
    if (index < 0 || index >= tracks.length) return null;
    return PlaybackQueue._(List.unmodifiable(tracks), index);
  }

  /// Titres, dans l'ordre de lecture.
  final List<QueuedTrack> tracks;

  /// Position du titre en cours.
  final int index;

  QueuedTrack get current => tracks[index];

  bool get hasNext => index < tracks.length - 1;

  bool get hasPrevious => index > 0;

  /// File placée sur le titre suivant ; `null` à la fin.
  PlaybackQueue? next() => hasNext ? PlaybackQueue._(tracks, index + 1) : null;

  /// File placée sur le titre précédent ; `null` au début.
  PlaybackQueue? previous() =>
      hasPrevious ? PlaybackQueue._(tracks, index - 1) : null;

  /// Titres à garder prêts, par priorité : le titre en cours, les
  /// [readyAhead] suivants, puis les [readyBehind] précédents ; chacun une
  /// fois.
  List<TrackId> readyWindow() {
    final last = index + readyAhead < tracks.length
        ? index + readyAhead
        : tracks.length - 1;
    final first = index - readyBehind > 0 ? index - readyBehind : 0;
    final ids = {
      for (var i = index; i <= last; i++) tracks[i].id,
      for (var i = index - 1; i >= first; i--) tracks[i].id,
    };
    return List.unmodifiable(ids);
  }
}
