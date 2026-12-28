import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/system_controls_link.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';

import '../player_fakes.dart';

final class _Linked {
  new() {
    session = PlaybackSession(resolver, engine);
    link = SystemControlsLink(session, controls);
  }

  final engine = FakeEngine();
  final resolver = FakeResolver();
  final controls = FakeSystemControls();
  late final PlaybackSession session;
  late final SystemControlsLink link;

  Future<void> start({int index = 0}) async {
    await session.start(
      PlaybackQueue.startingAt([trackOf('one'), trackOf('two')], index)!,
    );
    await pumpEventQueue();
  }
}

void main() {
  test('should show nothing before anything plays', () {
    final linked = _Linked();

    expect(linked.controls.shown, isEmpty);
  });

  test('should show the track that plays', () async {
    final linked = _Linked();

    await linked.start();

    final shown = linked.controls.last;
    expect(shown.track.title, 'one');
    expect(shown.playing, isTrue);
    expect(shown.duration, const Duration(minutes: 5));
    expect(shown.hasNext, isTrue);
  });

  test('should say when the last track has nothing after it', () async {
    final linked = _Linked();

    await linked.start(index: 1);

    expect(linked.controls.last.hasNext, isFalse);
  });

  test('should follow pauses and track changes', () async {
    final linked = _Linked();
    await linked.start();

    await linked.session.toggle();
    expect(linked.controls.last.playing, isFalse);

    await linked.session.next();
    await pumpEventQueue();
    expect(linked.controls.last.track.title, 'two');
  });

  test('should not repeat the position while it runs normally', () async {
    final linked = _Linked();
    await linked.start();
    final before = linked.controls.shown.length;

    for (var ms = 200; ms <= 2000; ms += 200) {
      linked.engine.positionChanges.add(Duration(milliseconds: ms));
    }

    expect(linked.controls.shown, hasLength(before));
  });

  test('should tell the position after a jump', () async {
    final linked = _Linked();
    await linked.start();

    linked.engine.positionChanges.add(const Duration(minutes: 2));

    expect(linked.controls.last.position, const Duration(minutes: 2));
  });

  test('should pass the system commands to the session', () async {
    final linked = _Linked();
    await linked.start();

    linked.controls.press(const PauseCommand());
    await pumpEventQueue();
    expect(linked.engine.calls, contains('pause'));

    linked.controls.press(const PlayCommand());
    await pumpEventQueue();
    expect(linked.session.state.status, PlaybackStatus.playing);

    linked.controls.press(const SeekCommand(Duration(seconds: 42)));
    await pumpEventQueue();
    expect(linked.engine.calls, contains('seek 42'));

    linked.controls.press(const NextCommand());
    await pumpEventQueue();
    expect(linked.session.state.track?.title, 'two');

    linked.controls.press(const PreviousCommand());
    await pumpEventQueue();
    expect(linked.session.state.track?.title, 'one');
  });

  test('should ignore play while playing and pause while paused', () async {
    final linked = _Linked();
    await linked.start();

    linked.controls.press(const PlayCommand());
    await pumpEventQueue();

    expect(linked.engine.calls, isNot(contains('pause')));
  });

  test('should shuffle from the system controls', () async {
    final linked = _Linked();
    await linked.start();

    linked.controls.press(const ShuffleCommand());
    await pumpEventQueue();

    expect(linked.session.state.queue?.shuffled, isTrue);
    expect(linked.controls.last.shuffled, isTrue);
  });

  test('should ignore like until likes exist', () async {
    final linked = _Linked();
    await linked.start();
    final before = linked.controls.shown.length;

    linked.controls.press(const LikeCommand());
    await pumpEventQueue();

    expect(linked.controls.shown, hasLength(before));
    expect(linked.session.state.status, PlaybackStatus.playing);
  });

  test('should pause when the system asks to stop', () async {
    final linked = _Linked();
    await linked.start();

    linked.controls.press(const StopCommand());
    await pumpEventQueue();

    expect(linked.session.state.status, PlaybackStatus.paused);
  });

  test('should clear the controls when the session ends', () async {
    final linked = _Linked();
    await linked.start();

    await linked.link.dispose();
    linked.controls.press(const NextCommand());
    await pumpEventQueue();

    expect(linked.controls.cleared, 1);
    expect(linked.session.state.track?.title, 'one');
  });
}
