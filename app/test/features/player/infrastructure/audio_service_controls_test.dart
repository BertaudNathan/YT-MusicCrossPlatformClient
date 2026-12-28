import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/audio_service_controls.dart';

import '../player_fakes.dart';

const SystemControlTexts _labels = (
  previous: 'Titre précédent',
  play: 'Lire',
  pause: 'Mettre en pause',
  next: 'Titre suivant',
  like: "J'aime",
  shuffle: 'Lecture aléatoire',
  channel: 'Lecture',
);

NowPlaying _nowPlaying({
  bool playing = true,
  bool loading = false,
  bool hasNext = true,
  bool shuffled = false,
}) => NowPlaying(
  track: trackOf('one'),
  playing: playing,
  loading: loading,
  position: const Duration(seconds: 30),
  duration: const Duration(minutes: 5),
  hasNext: hasNext,
  shuffled: shuffled,
);

void main() {
  test('should describe the track to the system', () {
    final controls = AudioServiceControls(_labels)..show(_nowPlaying());

    final item = controls.mediaItem.value;
    expect(item?.title, 'one');
    expect(item?.artist, 'Daft Punk');
    expect(item?.duration, const Duration(minutes: 5));
  });

  test('should show its state and localized buttons', () {
    final controls = AudioServiceControls(_labels)..show(_nowPlaying());

    final state = controls.playbackState.value;
    expect(state.playing, isTrue);
    expect(state.processingState, AudioProcessingState.ready);
    expect(state.updatePosition, const Duration(seconds: 30));
    expect(state.systemActions, contains(MediaAction.seek));
    expect(state.controls.map((c) => c.label), [
      'Titre précédent',
      'Mettre en pause',
      'Titre suivant',
      "J'aime",
      'Lecture aléatoire',
    ]);
    expect(state.androidCompactActionIndices, [0, 1, 2]);
  });

  test('should offer play when paused and no next at the end', () {
    final controls = AudioServiceControls(_labels)
      ..show(_nowPlaying(playing: false, hasNext: false));

    final state = controls.playbackState.value;
    expect(state.controls.map((c) => c.action), [
      MediaAction.skipToPrevious,
      MediaAction.play,
      MediaAction.custom,
      MediaAction.custom,
    ]);
    expect(state.androidCompactActionIndices, [0, 1]);
  });

  test('should offer like and shuffle beside the progress bar', () {
    final controls = AudioServiceControls(_labels)..show(_nowPlaying());

    final custom = controls.playbackState.value.controls.skip(3);
    expect(custom.map((c) => c.customAction?.name), ['like', 'shuffle']);
    expect(custom.map((c) => c.androidIcon), [
      'drawable/media_like',
      'drawable/media_shuffle',
    ]);
  });

  test('should show when shuffle is on', () {
    final controls = AudioServiceControls(_labels)
      ..show(_nowPlaying(shuffled: true));

    expect(
      controls.playbackState.value.controls.last.androidIcon,
      'drawable/media_shuffle_on',
    );
  });

  test('should say when the track is loading', () {
    final controls = AudioServiceControls(_labels)
      ..show(_nowPlaying(loading: true));

    expect(
      controls.playbackState.value.processingState,
      AudioProcessingState.loading,
    );
  });

  test('should go idle once cleared', () {
    final controls = AudioServiceControls(_labels)
      ..show(_nowPlaying())
      ..clear();

    expect(controls.mediaItem.value, isNull);
    expect(controls.playbackState.value.playing, isFalse);
    expect(
      controls.playbackState.value.processingState,
      AudioProcessingState.idle,
    );
  });

  test('should forget the cached artwork once cleared', () {
    var forgotten = 0;
    AudioServiceControls(_labels, forgetArtwork: () async => forgotten++)
      ..show(_nowPlaying())
      ..clear();

    expect(forgotten, 1);
  });

  test('should turn the system requests into commands', () async {
    final controls = AudioServiceControls(_labels);
    final commands = <MediaCommand>[];
    controls.commands.listen(commands.add);

    await controls.play();
    await controls.pause();
    await controls.skipToNext();
    await controls.skipToPrevious();
    await controls.seek(const Duration(seconds: 42));
    await controls.stop();

    expect(commands.map((c) => c.runtimeType), [
      PlayCommand,
      PauseCommand,
      NextCommand,
      PreviousCommand,
      SeekCommand,
      StopCommand,
    ]);
    expect((commands[4] as SeekCommand).position, const Duration(seconds: 42));
  });

  test('should turn like and shuffle into commands', () async {
    final controls = AudioServiceControls(_labels);
    final commands = <MediaCommand>[];
    controls.commands.listen(commands.add);

    await controls.customAction('like');
    await controls.customAction('shuffle');
    await controls.customAction('unknown');

    expect(commands.map((c) => c.runtimeType), [LikeCommand, ShuffleCommand]);
  });

  test('should toggle on a headset button click', () async {
    final controls = AudioServiceControls(_labels)..show(_nowPlaying());
    final commands = <MediaCommand>[];
    controls.commands.listen(commands.add);

    await controls.click();

    expect(commands.single, isA<PauseCommand>());
  });
}
