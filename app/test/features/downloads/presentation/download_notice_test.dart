import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/downloads/domain/download_batch.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../download_fakes.dart';

DownloadSummary _summary(int done, int total, {int failed = 0, double? part}) =>
    DownloadSummary(
      total: total,
      done: done,
      failed: failed,
      fraction: part ?? (done + failed) / total,
    );

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  test('should show the progress of the batch', () {
    final notifications = FakeNotifications();

    DownloadNoticeLink(notifications).follow(_summary(5, 12, part: 0.4567), en);

    expect(
      notifications.shown.single,
      const ProgressNotice(
        title: 'Downloading 12 tracks',
        body: '5 of 12 · 45%',
        fraction: 0.45,
      ),
    );
  });

  test('should update only when what it says changes', () {
    final notifications = FakeNotifications();
    DownloadNoticeLink(notifications)
      ..follow(_summary(1, 4, part: 0.301), en)
      ..follow(_summary(1, 4, part: 0.309), en)
      ..follow(_summary(1, 4, part: 0.31), en);

    expect(notifications.shown, hasLength(2));
  });

  test('should end with what was downloaded, then what failed', () {
    final notifications = FakeNotifications();
    DownloadNoticeLink(notifications)
      ..follow(_summary(0, 3), en)
      ..follow(_summary(2, 3, failed: 1), en);

    expect(
      notifications.shown.last,
      const ProgressNotice(
        title: '2 tracks downloaded',
        body: '1 failed: touch to see it.',
      ),
    );
  });

  test('should say so in French', () {
    final notifications = FakeNotifications();
    DownloadNoticeLink(notifications)
      ..follow(_summary(1, 2, part: 0.5), fr)
      ..follow(_summary(2, 2), fr);

    expect(notifications.shown.first?.title, 'Téléchargement de 2 titres');
    expect(notifications.shown.first?.body, '1 sur 2 · 50 %');
    expect(
      notifications.shown.last,
      const ProgressNotice(
        title: '2 titres téléchargés',
        body: 'Prêts à écouter hors connexion.',
      ),
    );
  });

  test('should not announce a batch it did not see running', () {
    final notifications = FakeNotifications();

    DownloadNoticeLink(notifications).follow(_summary(2, 2), en);

    expect(notifications.shown, isEmpty);
  });

  test('should take the notification away when nothing is left', () {
    final notifications = FakeNotifications();
    DownloadNoticeLink(notifications)
      ..follow(_summary(0, 2), en)
      ..follow(null, en)
      ..follow(null, en);

    expect(notifications.shown.last, isNull);
    expect(notifications.shown, hasLength(2));
  });
}
