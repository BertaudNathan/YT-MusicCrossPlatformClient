import 'package:ytmusic_client/features/downloads/infrastructure/download_platform.dart';

/// Pas de téléchargement sur le web (offline.md).
DownloadPlatform platformDownloads() => const NoDownloads();
