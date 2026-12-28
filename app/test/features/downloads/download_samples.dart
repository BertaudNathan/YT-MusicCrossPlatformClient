import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Identifiant de test, valide.
DownloadId downloadIdOf(String raw) =>
    DownloadId.create(raw).fold((id) => id, (f) => throw StateError(f.code));

final DownloadTrack getLucky = DownloadTrack(
  id: downloadIdOf('5NV6Rdv1a3I'),
  title: 'Get Lucky',
  artists: [
    Credit(
      'Daft Punk',
      pageId: 'UC_kRDKYrUlrbtrSiyu5Tflg',
      artwork: ArtworkUrl.parse('https://yt3.ggpht.com/daft'),
    ),
  ],
  album: const Credit('Random Access Memories', pageId: 'MPREb_ram2013aaa'),
  duration: const Duration(seconds: 369),
  artwork: ArtworkUrl.parse('https://lh3.googleusercontent.com/ram'),
);

final DownloadTrack giveLife = DownloadTrack(
  id: downloadIdOf('IluRBvnYMoY'),
  title: 'Give Life Back to Music',
  artists: const [],
  artwork: ArtworkUrl.parse('https://lh3.googleusercontent.com/ram'),
);

final DateTime requested = DateTime.utc(2026, 12, 27, 10);

/// Téléchargement de [track], demandé [minutes] minutes après [requested].
Download downloadOf(
  DownloadTrack track, {
  DownloadStatus status = DownloadStatus.waiting,
  int minutes = 0,
}) => Download(
  track: track,
  status: status,
  requestedAt: requested.add(Duration(minutes: minutes)),
);
