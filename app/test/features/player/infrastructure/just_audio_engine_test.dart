import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/infrastructure/just_audio_engine.dart';

final class _Player extends Mock implements AudioPlayer;

final class _Harness {
  new() {
    when(() => player.playingStream).thenAnswer((_) => playing.stream);
    when(() => player.positionStream).thenAnswer((_) => position.stream);
    when(() => player.processingStateStream)
        .thenAnswer((_) => processing.stream);
    when(() => player.errorStream).thenAnswer((_) => errors.stream);
    when(player.play).thenAnswer((_) async {});
    when(player.pause).thenAnswer((_) async {});
    when(player.stop).thenAnswer((_) async {});
    when(player.dispose).thenAnswer((_) async {});
    when(() => player.seek(any())).thenAnswer((_) async {});
  }

  final player = _Player();
  final playing = StreamController<bool>.broadcast();
  final position = StreamController<Duration>.broadcast();
  final processing = StreamController<ProcessingState>.broadcast();
  final errors = StreamController<PlayerException>.broadcast();
  late final engine = JustAudioEngine(player);
}

final _stream = StreamSource(
  uri: Uri.parse('https://api.test/v1/streams/khnokW3Mw24'),
  headers: const {'Authorization': 'Bearer ya29.access'},
);

String? _failureOf(Result<Duration?, PlaybackFailure> outcome) =>
    outcome.fold((_) => null, (f) => f.code);

void main() {
  setUpAll(() => registerFallbackValue(Duration.zero));

  test('should load the stream and give its duration', () async {
    final h = _Harness();
    when(
      () => h.player.setUrl(
        'https://api.test/v1/streams/khnokW3Mw24',
        headers: {'Authorization': 'Bearer ya29.access'},
      ),
    ).thenAnswer((_) async => const Duration(minutes: 5));

    final outcome = await h.engine.load(_stream);

    expect(outcome.fold((d) => d, (f) => f.code), const Duration(minutes: 5));
  });

  test('should report a stream that does not load', () async {
    final h = _Harness();
    when(() => h.player.setUrl(any(), headers: any(named: 'headers')))
        .thenThrow(PlayerException(0, 'Source error', null));

    expect(_failureOf(await h.engine.load(_stream)), 'playback_unexpected');
  });

  test('should ignore a load cut short by the next one', () async {
    final h = _Harness();
    when(() => h.player.setUrl(any(), headers: any(named: 'headers')))
        .thenThrow(PlayerInterruptedException('Loading interrupted'));

    expect(_failureOf(await h.engine.load(_stream)), isNull);
  });

  test('should not wait for the end of the track to start it', () async {
    final h = _Harness();
    final end = Completer<void>();
    when(h.player.play).thenAnswer((_) => end.future);

    await h.engine.play();

    verify(h.player.play).called(1);
  });

  test('should pass the controls on', () async {
    final h = _Harness();

    await h.engine.pause();
    await h.engine.seek(const Duration(seconds: 42));
    await h.engine.stop();
    await h.engine.dispose();

    verify(h.player.pause).called(1);
    verify(() => h.player.seek(const Duration(seconds: 42))).called(1);
    verify(h.player.stop).called(1);
    verify(h.player.dispose).called(1);
  });

  test('should relay playing changes and positions', () async {
    final h = _Harness();
    final playing = <bool>[];
    final positions = <Duration>[];
    h.engine.playing.listen(playing.add);
    h.engine.position.listen(positions.add);

    h.playing.add(true);
    h.position.add(const Duration(seconds: 3));
    await pumpEventQueue();

    expect(playing, [true]);
    expect(positions, [const Duration(seconds: 3)]);
  });

  test('should tell when the track ends', () async {
    final h = _Harness();
    var ends = 0;
    h.engine.completed.listen((_) => ends++);

    h.processing
      ..add(ProcessingState.ready)
      ..add(ProcessingState.completed);
    await pumpEventQueue();

    expect(ends, 1);
  });

  test('should report playback errors', () async {
    final h = _Harness();
    final failures = <PlaybackFailure>[];
    h.engine.failures.listen(failures.add);

    h.errors.add(PlayerException(2, 'Network', null));
    await pumpEventQueue();

    expect(failures, [PlaybackFailure.unexpected]);
  });
}
