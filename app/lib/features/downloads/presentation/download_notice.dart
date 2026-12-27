import 'package:ytmusic_client/features/downloads/domain/download_batch.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Fait suivre à la notification l'avancement du lot de téléchargements :
/// elle n'est mise à jour que quand ce qu'elle dit change (au plus une fois
/// par pour cent), dit la fin d'un lot vu en route, et disparaît quand il
/// n'y a plus de lot.
final class DownloadNoticeLink {
  new(this._notifications);

  final DownloadNotifications _notifications;
  ProgressNotice? _shown;

  /// Suit le nouvel état [summary] du lot, dit dans la langue [l10n].
  void follow(DownloadSummary? summary, AppLocalizations l10n) {
    if (summary == null) return clear();
    if (summary.finished && !(_shown?.running ?? false)) return;
    final notice = noticeOf(summary, l10n);
    if (notice != _shown) _send(notice);
  }

  /// Retire la notification, s'il y en a une.
  void clear() {
    if (_shown != null) _send(null);
  }

  void _send(ProgressNotice? notice) {
    _shown = notice;
    // Un échec du système ne gêne pas les téléchargements eux-mêmes.
    (notice == null ? _notifications.clear() : _notifications.show(notice))
        .ignore();
  }
}

/// Ce que dit la notification pour [summary].
ProgressNotice noticeOf(DownloadSummary summary, AppLocalizations l10n) {
  if (summary.finished) {
    return ProgressNotice(
      title: l10n.downloadNoticeDone(summary.done),
      body: summary.failed > 0
          ? l10n.downloadNoticeFailed(summary.failed)
          : l10n.downloadNoticeReady,
    );
  }
  final percent = (summary.fraction * 100).floor().clamp(0, 99);
  return ProgressNotice(
    title: l10n.downloadNoticeRunning(summary.total),
    body: l10n.downloadNoticeProgress(summary.done, summary.total, percent),
    fraction: percent / 100,
  );
}
