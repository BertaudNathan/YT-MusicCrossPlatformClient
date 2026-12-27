import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';

/// Marque des notifications de l'app : seule celle des téléchargements ouvre
/// leur page.
const downloadNoticePayload = 'downloads';

const _noticeId = 7301;
const _channelId = 'downloads';

/// Identité de l'app pour les notifications de Windows, sans paquet MSIX.
const _windowsAppId = 'BertaudNathan.YtMusicClient.Desktop.1';
const _windowsGuid = '5a0d1f4e-3c2b-4e8a-9a51-7d3f0c6b2e91';

/// Notification d'avancement des téléchargements (ADR 0030) : barre de
/// progression sur Android et Windows, texte seul sur iOS, où la mise à
/// jour est plus rare pour ne pas réveiller l'écran.
final class LocalDownloadNotifications implements DownloadNotifications {
  new(
    this._plugin, {
    required this._channelName,
    required this._platform,
    this._now = DateTime.now,
  });

  /// Intervalle minimal entre deux mises à jour sur iOS, où chacune remplace
  /// la notification.
  static const iosEvery = Duration(seconds: 10);

  final FlutterLocalNotificationsPlugin _plugin;
  final String _channelName;
  final TargetPlatform _platform;
  final DateTime Function() _now;
  final _opened = StreamController<void>.broadcast();
  late final Future<bool> _ready = _start();
  bool _launchedByNotice = false;
  bool _asked = false;
  ProgressNotice? _shown;
  DateTime? _shownAt;

  @override
  Stream<void> get opened async* {
    await _ready;
    if (_launchedByNotice) {
      _launchedByNotice = false;
      yield null;
    }
    yield* _opened.stream;
  }

  Future<bool> _start() async {
    final started = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('notification_download'),
        // Demandée au premier téléchargement, pas au lancement.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        windows: WindowsInitializationSettings(
          appName: 'YT Music',
          appUserModelId: _windowsAppId,
          guid: _windowsGuid,
          groupName: _channelId,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == downloadNoticePayload) _opened.add(null);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    _launchedByNotice =
        (launch?.didNotificationLaunchApp ?? false) &&
        launch?.notificationResponse?.payload == downloadNoticePayload;
    return started ?? false;
  }

  @override
  Future<void> show(ProgressNotice notice) async {
    if (!await _ready) return;
    await _askOnce();
    if (_tooSoon(notice)) return;
    final previous = _shown;
    _shown = notice;
    _shownAt = _now();
    if (_platform == TargetPlatform.windows &&
        notice.running &&
        previous != null &&
        previous.running &&
        previous.title == notice.title) {
      // Mettre à jour la barre ne fait pas réapparaître la notification.
      await _plugin
          .resolvePlatformSpecificImplementation<
            FlutterLocalNotificationsWindows
          >()
          ?.updateProgressBar(
            notificationId: _noticeId,
            progressBar: windowsBarOf(notice),
          );
      return;
    }
    await _plugin.show(
      id: _noticeId,
      title: notice.title,
      body: notice.body,
      payload: downloadNoticePayload,
      notificationDetails: detailsOf(notice, _channelName),
    );
  }

  bool _tooSoon(ProgressNotice notice) {
    final shownAt = _shownAt;
    return _platform == TargetPlatform.iOS &&
        notice.running &&
        (_shown?.running ?? false) &&
        shownAt != null &&
        _now().difference(shownAt) < iosEvery;
  }

  Future<void> _askOnce() async {
    if (_asked) return;
    _asked = true;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true);
  }

  @override
  Future<void> clear() async {
    if (!await _ready) return;
    _shown = null;
    await _plugin.cancel(id: _noticeId);
  }
}

/// Détails de [notice] pour chaque système.
NotificationDetails detailsOf(ProgressNotice notice, String channelName) {
  final running = notice.running;
  return NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      channelName,
      importance: Importance.low,
      priority: Priority.low,
      category: AndroidNotificationCategory.progress,
      onlyAlertOnce: true,
      showProgress: running,
      maxProgress: 100,
      progress: ((notice.fraction ?? 1) * 100).round(),
      ongoing: running,
      autoCancel: !running,
      // Si l'app s'arrête, une notification figée disparaît d'elle-même.
      timeoutAfter: running ? const Duration(minutes: 10).inMilliseconds : null,
    ),
    iOS: DarwinNotificationDetails(
      threadIdentifier: _channelId,
      presentSound: false,
      // En route : rangée sans bannière ; la fin, elle, se montre.
      interruptionLevel: running
          ? InterruptionLevel.passive
          : InterruptionLevel.active,
    ),
    windows: WindowsNotificationDetails(
      audio: WindowsNotificationAudio.silent(),
      progressBars: [if (running) windowsBarOf(notice)],
    ),
  );
}

/// Barre de progression de Windows pour [notice].
WindowsProgressBar windowsBarOf(ProgressNotice notice) => WindowsProgressBar(
  id: _channelId,
  status: notice.body,
  value: notice.fraction,
  // Toujours renseigné : sinon, la mise à jour ne pourrait plus le changer.
  label: '',
);
