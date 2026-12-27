import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/local_tracks.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Lit les titres gardés sur l'appareil sans passer par le réseau, et
/// demande les autres au serveur.
final class LocalFirstResolver implements StreamResolver {
  const new(this._local, this._remote, {required this._offline});

  final LocalTracks _local;
  final StreamResolver _remote;

  /// Vrai tant que le serveur est hors d'atteinte.
  final bool Function() _offline;

  @override
  bool isKept(TrackId track) => _local.available.contains(track);

  @override
  bool canPlay(TrackId track) => isKept(track) || !_offline();

  @override
  Future<Result<PlayableAudio, PlaybackFailure>> resolve(TrackId track) async {
    if (isKept(track)) {
      final audio = await _local.audioOf(track);
      if (audio != null) return Success(audio);
    }
    // Sans attendre l'échec d'une requête.
    if (_offline()) return const Err(PlaybackFailure.offline);
    return await _remote.resolve(track);
  }

  @override
  void keepReady(List<TrackId> tracks) {
    final local = _local.available;
    _remote.keepReady([
      for (final track in tracks)
        if (!local.contains(track)) track,
    ]);
  }
}
