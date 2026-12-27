import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_vault.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/player/domain/local_tracks.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Titres téléchargés du compte connecté, pour le lecteur. Suit les
/// téléchargements sans se recréer : la lecture n'est pas interrompue.
final localTracksProvider = Provider<LocalTracks>((ref) {
  final tracks = _DownloadedTracks(
    (id) async => await ref.read(downloadManagerProvider).value?.audioOf(id),
  );
  ref
    // Gardé ouvert : c'est lui qui ouvre les fichiers.
    ..listen(downloadManagerProvider, (_, _) {})
    ..listen(downloadStatusesProvider, (_, statuses) {
      tracks.available = {
        for (final MapEntry(key: id, value: status) in statuses.entries)
          if (status == DownloadStatus.done)
            ?TrackId.create(id.value).fold((id) => id, (_) => null),
      };
    }, fireImmediately: true);
  return tracks;
});

final class _DownloadedTracks implements LocalTracks {
  new(this._open);

  final Future<DownloadedAudio?> Function(DownloadId id) _open;

  @override
  Set<TrackId> available = const {};

  @override
  Future<LocalAudio?> audioOf(TrackId track) async {
    final audio = await DownloadId.create(track.value)
        .fold(_open, (_) async => null);
    return audio == null ? null : _PlayableDownload(audio);
  }
}

final class _PlayableDownload implements LocalAudio {
  const new(this._audio);

  final DownloadedAudio _audio;

  @override
  int get length => _audio.length;

  @override
  String get contentType => _audio.contentType;

  @override
  Stream<Uint8List> read(int start, int end) => _audio.read(start, end);
}
