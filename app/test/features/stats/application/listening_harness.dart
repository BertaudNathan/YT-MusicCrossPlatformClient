import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/stats/application/listening_recorder.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';

import '../../player/player_fakes.dart';
import '../stats_fakes.dart';

/// Heure de la première écoute.
final listeningStart = DateTime.utc(2026, 12, 28, 20);

/// Garde aussi chaque enregistrement, dans l'ordre.
final class RecordingListeningStore implements ListeningStore {
  final kept = MemoryListeningStore();
  final saved = <ListeningEvent>[];
  bool broken = false;

  @override
  Future<void> save(ListeningEvent event) async {
    if (broken) throw StateError('closed');
    saved.add(event);
    await kept.save(event);
  }

  @override
  Future<List<ListeningEvent>> ofYear(int year) => kept.ofYear(year);

  @override
  Stream<List<ListeningEvent>> watchYear(int year) => kept.watchYear(year);

  @override
  Future<List<int>> years() => kept.years();

  @override
  Stream<List<int>> watchYears() => kept.watchYears();

  @override
  Future<void> erase(ListeningScope scope) async {
    if (broken) throw StateError('closed');
    await kept.erase(scope);
  }

  @override
  Future<void> removeBefore(int year) => kept.removeBefore(year);
}

/// Lecture pilotée par le test, dont les écoutes sont enregistrées.
final class Listener implements Clock {
  new() {
    recorder = ListeningRecorder(
      session,
      store,
      clock: this,
      elapsed: () => elapsed,
      utcOffsetOf: (_) => const Duration(hours: 1),
      newId: () => eventIdOf(++_ids).value,
    );
    addTearDown(session.close);
    addTearDown(recorder.dispose);
  }

  final engine = FakeEngine();
  final store = RecordingListeningStore();
  late final session = PlaybackSession(FakeResolver(), engine);
  late final ListeningRecorder recorder;
  Duration elapsed = Duration.zero;
  Duration position = Duration.zero;
  int _ids = 0;

  @override
  DateTime now() => listeningStart.add(elapsed);

  Future<void> start([List<String> names = const ['one', 'two']]) async {
    await session.start(
      PlaybackQueue.startingAt([for (final n in names) trackOf(n)], 0)!,
    );
    await pumpEventQueue();
    position = Duration.zero;
  }

  /// Le temps passe ; le moteur n'annonce sa position qu'à la fin.
  void pass(Duration time, {Duration? heard}) {
    elapsed += time;
    position += heard ?? time;
    engine.positionChanges.add(position);
  }

  /// Écoute [seconds], une position par seconde, à partir de [from] si le
  /// moteur vient de charger un titre.
  void listen(int seconds, {int? from}) {
    if (from != null) position = Duration(seconds: from);
    for (var i = 0; i < seconds; i++) {
      pass(const Duration(seconds: 1));
    }
  }

  Future<void> seek(int seconds) async {
    position = Duration(seconds: seconds);
    await session.seek(position);
  }

  Future<List<(String, int)>> heard() async => [
    for (final event in await store.ofYear(2026))
      (event.track.title, event.listened.inSeconds),
  ];
}
