import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';

/// Textes des contrôles du système, dans la langue de l'app : libellés des
/// boutons et nom du canal de notification Android.
typedef SystemControlTexts = ({
  String previous,
  String play,
  String pause,
  String next,
  String like,
  String shuffle,
  String channel,
});

/// Contrôles du système par `audio_service` : écran verrouillé et
/// notification (Android, iOS), centre de contrôle (macOS), contrôles média
/// de Windows (`audio_service_win`) et MPRIS (`audio_service_mpris`).
final class AudioServiceControls extends BaseAudioHandler
    implements SystemMediaControls {
  /// [forgetArtwork] efface les pochettes téléchargées pour la notification :
  /// elles disent ce qui a été écouté.
  new(this._texts, {Future<void> Function()? forgetArtwork})
    : _forgetArtwork = forgetArtwork ?? _nothing;

  static Future<void> _nothing() async {}

  static const _like = 'like';
  static const _shuffle = 'shuffle';

  final SystemControlTexts _texts;
  final Future<void> Function() _forgetArtwork;
  final _commands = StreamController<MediaCommand>.broadcast(sync: true);

  @override
  Stream<MediaCommand> get commands => _commands.stream;

  @override
  void show(NowPlaying nowPlaying) {
    final track = nowPlaying.track;
    mediaItem.add(
      MediaItem(
        id: track.id.value,
        title: track.title,
        artist: [for (final a in track.artists) a.name].join(', '),
        album: track.album?.name,
        artUri: track.artwork,
        duration: nowPlaying.duration ?? track.duration,
      ),
    );
    playbackState.add(_stateOf(nowPlaying));
  }

  @override
  void clear() {
    playbackState.add(PlaybackState());
    mediaItem.add(null);
    unawaited(_forgetArtwork());
  }

  @override
  Future<void> play() async => _commands.add(const PlayCommand());

  @override
  Future<void> pause() async => _commands.add(const PauseCommand());

  @override
  Future<void> skipToNext() async => _commands.add(const NextCommand());

  @override
  Future<void> skipToPrevious() async => _commands.add(const PreviousCommand());

  @override
  Future<void> seek(Duration position) async =>
      _commands.add(SeekCommand(position));

  @override
  Future<void> stop() async => _commands.add(const StopCommand());

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    final command = switch (name) {
      _like => const LikeCommand(),
      _shuffle => const ShuffleCommand(),
      _ => null,
    };
    if (command != null) _commands.add(command);
  }

  PlaybackState _stateOf(NowPlaying nowPlaying) {
    final controls = [
      MediaControl.skipToPrevious.copyWith(label: _texts.previous),
      if (nowPlaying.playing)
        MediaControl.pause.copyWith(label: _texts.pause)
      else
        MediaControl.play.copyWith(label: _texts.play),
      if (nowPlaying.hasNext)
        MediaControl.skipToNext.copyWith(label: _texts.next),
      ..._customOf(nowPlaying),
    ];
    return PlaybackState(
      controls: controls,
      systemActions: const {MediaAction.seek},
      // Vue compacte : précédent, lecture, suivant ; Android 13+ place les
      // actions personnalisées à droite de la barre de position.
      androidCompactActionIndices: [
        for (var i = 0; i < controls.length; i++)
          if (controls[i].action != MediaAction.custom) i,
      ],
      processingState: nowPlaying.loading
          ? AudioProcessingState.loading
          : AudioProcessingState.ready,
      playing: nowPlaying.playing,
      updatePosition: nowPlaying.position,
    );
  }

  // Icônes de `android/app/src/main/res/drawable`, gardées par `raw/keep.xml`.
  List<MediaControl> _customOf(NowPlaying nowPlaying) => [
    MediaControl.custom(
      androidIcon: 'drawable/media_like',
      label: _texts.like,
      name: _like,
    ),
    MediaControl.custom(
      androidIcon: nowPlaying.shuffled
          ? 'drawable/media_shuffle_on'
          : 'drawable/media_shuffle',
      label: _texts.shuffle,
      name: _shuffle,
    ),
  ];
}
