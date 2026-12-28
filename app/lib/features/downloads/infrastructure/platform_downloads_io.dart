import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:path_provider/path_provider.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/infrastructure/api_client.dart';
import 'package:ytmusic_client/core/infrastructure/stream_address.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/infrastructure/native_space_files.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/background_transfers.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/download_platform.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/file_download_vault.dart';

/// Téléchargements en arrière-plan, chiffrés dans l'espace du compte.
DownloadPlatform platformDownloads() => NativeDownloads(FileDownloader());

/// Téléchargements des plateformes natives (ADR 0028).
final class NativeDownloads implements DownloadPlatform {
  const new(this._downloader);

  /// Titres demandés à la fois : le serveur les prépare un à un auprès de
  /// YouTube, et la lecture en cours garde la priorité.
  static const _concurrent = 2;

  final FileDownloader _downloader;

  /// Dossier privé où l'audio arrive. Sur mobile, le cache de l'app, jamais
  /// sauvegardé ; ailleurs, son dossier de données : le dossier temporaire du
  /// bureau peut être commun à tous (Linux).
  static final IncomingFolder _incoming = Platform.isAndroid || Platform.isIOS
      ? const IncomingFolder(BaseDirectory.temporary, getTemporaryDirectory)
      : const IncomingFolder(
          BaseDirectory.applicationSupport,
          getApplicationSupportDirectory,
        );

  @override
  bool get supported => true;

  @override
  bool get waitsForWifi => Platform.isAndroid || Platform.isIOS;

  @override
  Future<OpenedDownloads?> open(
    AccountSpace space,
    AccessTokenSource tokens,
    AudioQuality Function() quality,
  ) async {
    await _downloader.configure(
      globalConfig: [(Config.holdingQueue, (_concurrent, null, null))],
    );
    final root = await getApplicationSupportDirectory();
    final folder = spaceDirectory(root, space.id);
    return (
      transfers: BackgroundTransfers(
        _downloader,
        tokens,
        owner: space.id.value,
        folder: _incoming,
        addressOf: (id) => streamAddress(
          apiBaseUrl,
          id.value,
          // AVPlayer ne lit pas l'Opus/WebM.
          mp4Only: Platform.isIOS || Platform.isMacOS,
          quality: quality(),
        ),
      ),
      vault: FileDownloadVault(
        Directory('${folder.path}/downloads'),
        key: space.key.bytes,
      ),
    );
  }

  @override
  Future<void> sweep() => sweepTransfers(_downloader, _incoming);
}
