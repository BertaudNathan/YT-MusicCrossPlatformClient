import 'dart:math';

import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// Actions sur la file d'attente (US-QUEUE-02 à 04) ; le titre en cours
/// continue.
extension QueueActions on PlaybackSession {
  /// [track] joué juste après le titre en cours, ou tout de suite si rien
  /// n'est en lecture.
  Future<void> playNext(QueuedTrack track) =>
      _addOrStart(track, (queue) => queue.playNext(track));

  /// [track] ajouté à la fin de la file, ou lu tout de suite si rien n'est
  /// en lecture.
  Future<void> addToQueue(QueuedTrack track) =>
      _addOrStart(track, (queue) => queue.add(track));

  /// Retire le titre [position] ; le titre en cours ne peut pas l'être.
  void removeFromQueue(int position) =>
      editQueue((queue) => queue.removeAt(position));

  /// Déplace le titre [from] à la place [to].
  void moveInQueue(int from, int to) =>
      editQueue((queue) => queue.move(from, to));

  /// Active ou désactive l'aléatoire.
  void toggleShuffle([Random? random]) => editQueue(
    (queue) =>
        queue.shuffled ? queue.unshuffle() : queue.shuffle(random ?? Random()),
  );

  /// Répétition suivante : aucune, file, titre.
  void cycleRepeat() => editQueue(
    (queue) => queue.withRepeat(
      PlaybackRepeat.values[(queue.repeat.index + 1) %
          PlaybackRepeat.values.length],
    ),
  );

  Future<void> _addOrStart(
    QueuedTrack track,
    PlaybackQueue Function(PlaybackQueue queue) change,
  ) async {
    if (state.queue == null) {
      final queue = PlaybackQueue.startingAt([track], 0);
      if (queue != null) await start(queue);
      return;
    }
    editQueue(change);
  }
}
