import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/queue_actions.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';

import '../../player/player_fakes.dart';
import 'listening_harness.dart';

void main() {
  _countingTests();
  _listeningTests();
  _savingTests();
}

void _countingTests() => group('ListeningRecorder, time heard', () {
  test('should record what was heard of a track', () async {
    final l = Listener();
    await l.start();
    l.listen(42);

    await l.session.next();
    await pumpEventQueue();

    final [event] = await l.store.ofYear(2026);
    expect(event.track.title, 'one');
    expect(event.track.id.value, 'one________');
    expect(event.track.artists.single.name, 'Daft Punk');
    expect(event.listened, const Duration(seconds: 42));
    expect(event.startedAt, listeningStart);
    expect(event.utcOffset, const Duration(hours: 1));
    expect(event.qualified, isTrue);
  });

  test('should not count a pause', () async {
    final l = Listener();
    await l.start();
    l.listen(5);
    await l.session.toggle();
    l.elapsed += const Duration(minutes: 10);
    await l.session.toggle();

    l.listen(5);
    await l.session.toggle();

    expect(await l.heard(), [('one', 10)]);
  });

  test('should not count what is skipped, forward or back', () async {
    final l = Listener();
    await l.start();
    l.listen(5);
    await l.seek(200);
    l.listen(5);
    await l.seek(10);
    l.listen(5);

    await l.session.toggle();

    expect(await l.heard(), [('one', 15)]);
  });

  test('should count positions that come late in the background', () async {
    final l = Listener();
    await l.start();

    l.pass(const Duration(minutes: 2));
    await l.session.toggle();

    expect(await l.heard(), [('one', 120)]);
  });

  test('should not count waiting for the network', () async {
    final l = Listener();
    await l.start();
    l
      ..listen(5)
      ..pass(const Duration(seconds: 30), heard: Duration.zero)
      ..listen(5);

    await l.session.toggle();

    expect(await l.heard(), [('one', 10)]);
  });
});

void _listeningTests() => group('ListeningRecorder, listens', () {
  test('should record each track apart', () async {
    final l = Listener();
    await l.start();
    l.listen(12);
    await l.session.next();
    await pumpEventQueue();
    l.listen(31, from: 0);

    await l.session.toggle();

    final events = await l.store.ofYear(2026);
    expect(await l.heard(), [('one', 12), ('two', 31)]);
    expect(events.map((e) => e.qualified), [false, true]);
    expect(
      events.last.startedAt,
      listeningStart.add(const Duration(seconds: 12)),
    );
  });

  test('should record a track again each time it repeats', () async {
    final l = Listener();
    await l.start(['one']);
    l.session
      ..cycleRepeat()
      ..cycleRepeat();
    expect(l.session.state.queue?.repeat, PlaybackRepeat.one);
    l.listen(40);

    l.engine.completions.add(null);
    await pumpEventQueue();
    l.listen(35, from: 0);
    await l.session.toggle();

    expect(await l.heard(), [('one', 40), ('one', 35)]);
  });

  test('should start a new listen after the end of the queue', () async {
    final l = Listener();
    await l.start(['one']);
    l.listen(40);
    l.engine.completions.add(null);
    await pumpEventQueue();
    l.elapsed += const Duration(hours: 1);

    await l.session.jumpTo(0);
    await pumpEventQueue();
    l.listen(3, from: 0);
    await l.session.toggle();

    expect(await l.heard(), [('one', 40), ('one', 3)]);
    expect(
      (await l.store.ofYear(2026)).last.startedAt,
      listeningStart.add(const Duration(hours: 1, seconds: 40)),
    );
  });

  test('should record from where the track resumes', () async {
    final l = Listener();
    l.session.restore(
      ResumePoint(
        queue: PlaybackQueue.startingAt([trackOf('one')], 0)!,
        position: const Duration(seconds: 90),
      ),
    );
    await l.session.toggle();
    await pumpEventQueue();
    l.listen(4, from: 90);

    await l.session.toggle();

    expect(await l.heard(), [('one', 4)]);
  });

  test('should keep one listen when the queue changes', () async {
    final l = Listener();
    await l.start();
    l.listen(4);
    await l.session.addToQueue(trackOf('three'));
    l.listen(4);

    await l.session.toggle();

    expect(await l.heard(), [('one', 8)]);
  });

  test('should record nothing for a track that cannot be played', () async {
    final l = Listener();
    l.engine.loadOutcome = const Err(PlaybackFailure.unexpected);
    await l.start(['one']);

    expect(l.store.saved, isEmpty);
  });

  test('should forget a track skipped at once', () async {
    final l = Listener();
    await l.start();
    l.pass(const Duration(milliseconds: 900));

    await l.session.next();
    await pumpEventQueue();

    expect(l.store.saved, isEmpty);
  });
});

void _savingTests() => group('ListeningRecorder, saving', () {
  test('should save every ten seconds, as the same listen', () async {
    final l = Listener();
    await l.start();

    l.listen(25);

    expect(l.store.saved.map((e) => e.listened.inSeconds), [10, 20]);
    expect(l.store.saved.map((e) => e.id).toSet(), hasLength(1));
  });

  test('should save the end when it is disposed', () async {
    final l = Listener();
    await l.start();
    l.listen(7);

    await l.recorder.dispose();
    l.listen(20);

    expect(await l.heard(), [('one', 7)]);
  });

  test('should not disturb playback when a listen cannot be saved', () async {
    final l = Listener();
    l.store.broken = true;
    await l.start();

    l.listen(12);
    await l.session.toggle();
    await pumpEventQueue();

    expect(l.session.state.status, PlaybackStatus.paused);
  });
});
