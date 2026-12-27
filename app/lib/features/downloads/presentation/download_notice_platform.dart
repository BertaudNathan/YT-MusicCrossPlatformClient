import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/local_download_notifications.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Notification d'avancement de la plateforme (ADR 0030) : Android, iOS et
/// Windows ; aucune ailleurs. Le nom de son canal (réglages d'Android) est
/// dans la langue [preferred] du lancement, comme les contrôles du lecteur.
DownloadNotifications downloadNotificationsFor(List<Locale> preferred) {
  final platform = defaultTargetPlatform;
  const notified = {
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.windows,
  };
  if (kIsWeb || !notified.contains(platform)) return const NoNotifications();
  final l10n = lookupAppLocalizations(
    basicLocaleListResolution(preferred, AppLocalizations.supportedLocales),
  );
  return LocalDownloadNotifications(
    FlutterLocalNotificationsPlugin(),
    channelName: l10n.downloadNoticeChannel,
    platform: platform,
  );
}
