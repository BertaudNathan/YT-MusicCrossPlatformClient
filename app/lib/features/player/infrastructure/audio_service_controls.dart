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
        artist: track.artists.join(', '),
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

  PlaybackState _stateOf(NowPlaying nowPlaying) {
    final controls = [
      MediaControl.skipToPrevious.copyWith(label: _texts.previous),
      if (nowPlaying.playing)
        MediaControl.pause.copyWith(label: _texts.pause)
      else
        MediaControl.play.copyWith(label: _texts.play),
      if (nowPlaying.hasNext)
        MediaControl.skipToNext.copyWith(label: _texts.next),
    ];
    return PlaybackState(
      controls: controls,
      systemActions: const {MediaAction.seek},
      androidCompactActionIndices: [
        for (var i = 0; i < controls.length; i++) i,
      ],
      processingState: nowPlaying.loading
          ? AudioProcessingState.loading
          : AudioProcessingState.ready,
      playing: nowPlaying.playing,
      updatePosition: nowPlaying.position,
    );
  }
}
