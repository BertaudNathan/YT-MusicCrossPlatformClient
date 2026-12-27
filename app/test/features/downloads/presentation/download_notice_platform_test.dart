import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/local_download_notifications.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice_platform.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.windows,
  ]) {
    test('should notify on ${platform.name}', () {
      debugDefaultTargetPlatformOverride = platform;

      expect(
        downloadNotificationsFor(const [Locale('fr')]),
        isA<LocalDownloadNotifications>(),
      );
    });
  }

  test('should not notify where downloads cannot be followed', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;

    expect(
      downloadNotificationsFor(const [Locale('en')]),
      isA<NoNotifications>(),
    );
  });
}
