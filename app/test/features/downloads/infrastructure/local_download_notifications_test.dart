import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/local_download_notifications.dart';

final class _Plugin extends Mock implements FlutterLocalNotificationsPlugin;

const _running = ProgressNotice(
  title: 'Downloading 4 tracks',
  body: '1 of 4 · 45%',
  fraction: 0.45,
);
const _later = ProgressNotice(
  title: 'Downloading 4 tracks',
  body: '2 of 4 · 60%',
  fraction: 0.6,
);
const _finished = ProgressNotice(
  title: '4 tracks downloaded',
  body: 'Ready to play offline.',
);

final class _Harness {
  new({
    NotificationAppLaunchDetails? launch,
    this.platform = TargetPlatform.android,
  }) {
    when(
      () => plugin.initialize(
        settings: any(named: 'settings'),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((call) async {
      tapped =
          call.namedArguments[#onDidReceiveNotificationResponse]
              as DidReceiveNotificationResponseCallback;
      return true;
    });
    when(plugin.getNotificationAppLaunchDetails)
        .thenAnswer((_) async => launch);
    when(
      () => plugin.show(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        notificationDetails: any(named: 'notificationDetails'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer(
      (call) async => shown.add(call.namedArguments[#body] as String),
    );
    when(() => plugin.cancel(id: any(named: 'id'))).thenAnswer((_) async {});
  }

  final plugin = _Plugin();
  final TargetPlatform platform;
  final shown = <String>[];
  late DidReceiveNotificationResponseCallback tapped;
  DateTime now = DateTime.utc(2026, 12, 27, 10);

  late final notifications = LocalDownloadNotifications(
    plugin,
    channelName: 'Downloads',
    platform: platform,
    now: () => now,
  );
}

NotificationResponse _tap(String payload) => NotificationResponse(
  notificationResponseType: NotificationResponseType.selectedNotification,
  payload: payload,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const InitializationSettings());
    registerFallbackValue(const NotificationDetails());
  });

  group('detailsOf', () {
    test('should show a silent, lasting progress bar while running', () {
      final android = detailsOf(_running, 'Downloads').android!;

      expect(
        (android.showProgress, android.progress, android.ongoing),
        (true, 45, true),
      );
      expect((android.onlyAlertOnce, android.channelName), (true, 'Downloads'));
      expect(android.timeoutAfter, isNotNull);
    });

    test('should end without a bar, to be swiped away', () {
      final details = detailsOf(_finished, 'Downloads');

      expect(
        (details.android!.showProgress, details.android!.autoCancel),
        (false, true),
      );
      expect(details.windows!.progressBars, isEmpty);
      expect(details.iOS!.interruptionLevel, InterruptionLevel.active);
    });

    test('should keep iOS quiet and Windows with its bar while running', () {
      final details = detailsOf(_running, 'Downloads');

      expect(details.iOS!.interruptionLevel, InterruptionLevel.passive);
      expect(details.windows!.progressBars.single.value, 0.45);
      expect(windowsBarOf(_running).status, '1 of 4 · 45%');
    });
  });

  test('should show the notice with the downloads payload', () async {
    final h = _Harness();

    await h.notifications.show(_running);
    await h.notifications.clear();

    verify(
      () => h.plugin.show(
        id: any(named: 'id'),
        title: 'Downloading 4 tracks',
        body: '1 of 4 · 45%',
        notificationDetails: any(named: 'notificationDetails'),
        payload: downloadNoticePayload,
      ),
    ).called(1);
    verify(() => h.plugin.cancel(id: any(named: 'id'))).called(1);
  });

  test('should update iOS at most every ten seconds, but always end', () async {
    final h = _Harness(platform: TargetPlatform.iOS);

    await h.notifications.show(_running);
    h.now = h.now.add(const Duration(seconds: 3));
    await h.notifications.show(_later);
    await h.notifications.show(_finished);
    h.now = h.now.add(LocalDownloadNotifications.iosEvery);
    await h.notifications.show(_running);

    expect(h.shown, ['1 of 4 · 45%', 'Ready to play offline.', '1 of 4 · 45%']);
  });

  test('should open the page for its own notification only', () async {
    final h = _Harness();
    final opened = <void>[];
    h.notifications.opened.listen(opened.add);
    await pumpEventQueue();

    h.tapped(_tap(downloadNoticePayload));
    h.tapped(_tap('other'));
    await pumpEventQueue();

    expect(opened, hasLength(1));
  });

  test('should open the page when the notice launched the app', () async {
    final h = _Harness(
      launch: NotificationAppLaunchDetails(
        true,
        notificationResponse: _tap(downloadNoticePayload),
      ),
    );

    expect(await h.notifications.opened.first.then((_) => true), isTrue);
  });
}
