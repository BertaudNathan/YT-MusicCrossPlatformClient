import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/queue_actions.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';

/// État du lecteur affiché partout (mini-lecteur).
final NotifierProvider<PlayerController, PlaybackState>
playerControllerProvider = NotifierProvider<PlayerController, PlaybackState>(
  PlayerController.new,
);

/// Pilote la session de lecture depuis l'interface.
class PlayerController extends Notifier<PlaybackState> {
  PlaybackSession get _session => ref.read(playbackSessionProvider);

  @override
  PlaybackState build() {
    final session = ref.watch(playbackSessionProvider);
    final changes = session.states.listen((next) => state = next);
    ref.onDispose(changes.cancel);
    return session.state;
  }

  /// Lit [tracks] à partir du titre [index].
  Future<void> playAll(List<QueuedTrack> tracks, int index) async {
    final queue = PlaybackQueue.startingAt(tracks, index);
    if (queue != null) await _session.start(queue);
  }

  Future<void> toggle() => _session.toggle();

  Future<void> next() => _session.next();

  Future<void> previous() => _session.previous();

  Future<void> seek(Duration position) => _session.seek(position);

  /// Avance de [offset] dans le titre (recule s'il est négatif).
  Future<void> seekBy(Duration offset) => _session.seekBy(offset);

  /// Lit le titre [position] de la file.
  Future<void> jumpTo(int position) => _session.jumpTo(position);

  Future<void> playNext(QueuedTrack track) => _session.playNext(track);

  Future<void> addToQueue(QueuedTrack track) => _session.addToQueue(track);

  void removeFromQueue(int position) => _session.removeFromQueue(position);

  void moveInQueue(int from, int to) => _session.moveInQueue(from, to);

  void toggleShuffle() => _session.toggleShuffle();

  void cycleRepeat() => _session.cycleRepeat();
}
