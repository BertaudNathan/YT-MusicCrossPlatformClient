import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/queue_actions.dart';
import 'package:ytmusic_client/features/player/application/queue_continuation.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

import '../player_fakes.dart';

final class _Harness {
  new() {
    // Lue ici : elle suit la session dès le départ.
    final continuation = this.continuation;
    addTearDown(session.close);
    addTearDown(continuation.dispose);
  }

  final engine = FakeEngine();
  final asked = <String>[];
  List<QueuedTrack>? radio = [trackOf('two'), trackOf('near'), trackOf('far')];
  Completer<void>? hold;
  bool enabled = true;
  late final session = PlaybackSession(FakeResolver(), engine);
  late final continuation = QueueContinuation(
    session,
    similarTo: (last) async {
      asked.add(last.title);
      final answer = radio;
      await hold?.future;
      return answer;
    },
    enabled: () => enabled,
  );

  List<String> get titles => [
    for (final track in session.state.queue!.tracks) track.title,
  ];

  String? get current => session.state.track?.title;

  Future<void> play(List<String> titles, [int index = 0]) async {
    await session.start(
      PlaybackQueue.startingAt([for (final t in titles) trackOf(t)], index)!,
    );
    await pumpEventQueue();
  }

  Future<void> end() async {
    engine.completions.add(null);
    await pumpEventQueue();
  }
}

void main() {
  test('should add the radio of the last track once it starts', () async {
    final h = _Harness();

    await h.play(['one', 'two']);
    expect(h.asked, isEmpty);
    await h.end();

    expect(h.current, 'two');
    expect(h.asked, ['two']);
    // Ceux que la file a déjà ne reviennent pas.
    expect(h.titles, ['one', 'two', 'near', 'far']);
    expect(h.engine.calls, isNot(contains('pause')));

    await h.end();
    expect(h.current, 'near');
  });

  test('should go on and on, each radio from the new last track', () async {
    final h = _Harness();
    await h.play(['two']);
    h.radio = [trackOf('far'), trackOf('new')];

    await h.session.jumpTo(2);
    await pumpEventQueue();

    expect(h.asked, ['two', 'far']);
    expect(h.titles, ['two', 'near', 'far', 'new']);
  });

  test('should ask only once while the last track plays', () async {
    final h = _Harness()..radio = null;
    await h.play(['two']);

    for (var i = 1; i < 5; i++) {
      h.engine.positionChanges.add(Duration(seconds: i));
    }
    await pumpEventQueue();

    expect(h.asked, ['two']);
  });

  test('should go on when the radio comes after the end', () async {
    final h = _Harness()..hold = Completer();
    await h.play(['two']);
    await h.end();
    expect(h.session.state.status, PlaybackStatus.paused);

    h.hold!.complete();
    await pumpEventQueue();

    expect(h.current, 'near');
    expect(h.session.state.status, PlaybackStatus.playing);
    expect(h.asked, ['two']);
  });

  test('should try again at the end when the radio failed', () async {
    final h = _Harness()..radio = null;
    await h.play(['two']);
    h.radio = [trackOf('near')];

    await h.end();

    // « near » est à son tour le dernier.
    expect(h.asked, ['two', 'two', 'near']);
    expect(h.current, 'near');
  });

  test('should stop at the end without a radio', () async {
    final h = _Harness()..radio = null;
    await h.play(['two']);

    await h.end();

    expect(h.titles, ['two']);
    expect(h.session.state.status, PlaybackStatus.paused);
  });

  test('should not interrupt the last track played again', () async {
    final h = _Harness()..hold = Completer();
    await h.play(['two']);
    await h.end();
    await h.session.toggle();
    await pumpEventQueue();

    h.hold!.complete();
    await pumpEventQueue();

    expect(h.current, 'two');
    expect(h.titles, ['two', 'near', 'far']);
  });

  test('should drop the radio of a queue replaced meanwhile', () async {
    final h = _Harness()..hold = Completer();
    await h.play(['two']);
    final first = h.hold!;
    h.hold = null;
    await h.play(['one', 'three']);

    first.complete();
    await pumpEventQueue();

    expect(h.titles, ['one', 'three']);
  });

  test('should let tracks added by hand play first', () async {
    final h = _Harness()..hold = Completer();
    await h.play(['two']);
    await h.session.addToQueue(trackOf('mine'));

    h.hold!.complete();
    h.hold = null;
    await pumpEventQueue();
    expect(h.titles, ['two', 'mine']);

    await h.end();
    expect(h.asked, ['two', 'mine']);
    expect(h.titles, ['two', 'mine', 'near', 'far']);
  });

  test('should leave a repeated queue or track alone', () async {
    final h = _Harness();
    await h.play(['one', 'two']);
    h.session.cycleRepeat();
    await h.end();
    h.session.cycleRepeat();
    await h.end();

    expect(h.asked, isEmpty);
    expect(h.titles, ['one', 'two']);
  });

  test('should do nothing when turned off', () async {
    final h = _Harness()..enabled = false;
    await h.play(['two']);
    await h.end();

    expect(h.asked, isEmpty);
    expect(h.session.state.status, PlaybackStatus.paused);
  });

  test('should wait for the music to ask after a restart', () async {
    final h = _Harness();
    await h.play(['two']);
    await h.session.toggle();
    h.asked.clear();

    h.engine.positionChanges.add(const Duration(seconds: 3));
    await pumpEventQueue();

    expect(h.asked, isEmpty);
  });
}
