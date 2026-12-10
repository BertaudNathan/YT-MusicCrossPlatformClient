import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// File de lecture : des titres et celui en cours. Immuable ; avancer donne
/// une nouvelle file.
@immutable
final class PlaybackQueue {
  const new _(this.tracks, this.index);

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
}
