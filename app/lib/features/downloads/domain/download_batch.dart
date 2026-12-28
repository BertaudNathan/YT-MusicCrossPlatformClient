import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Où en est un lot de téléchargements, pour la notification d'avancement.
@immutable
final class DownloadSummary {
  const new({
    required this.total,
    required this.done,
    required this.failed,
    required this.fraction,
  });

  /// Titres du lot.
  final int total;

  /// Titres gardés sur l'appareil.
  final int done;

  /// Titres abandonnés.
  final int failed;

  /// Part du lot reçue, de 0 à 1 : chaque titre fini compte en entier,
  /// chaque titre en route pour sa part reçue.
  final double fraction;

  /// Plus aucun titre du lot n'attend.
  bool get finished => done + failed == total;
}

/// Titres demandés ensemble (glossaire : DownloadBatch) : un titre demandé
/// pendant qu'un autre est en route rejoint le lot ; une fois tous finis, le
/// lot reste, pour être résumé, jusqu'à la demande suivante, qui en ouvre un
/// nouveau.
@immutable
final class DownloadBatch {
  const new _(this._ids, {required this._finished});

  /// Aucun lot.
  static const empty = DownloadBatch._({}, finished: true);

  final Set<DownloadId> _ids;

  /// Plus rien n'attendait au dernier état suivi.
  final bool _finished;

  /// Le lot après ce nouvel état des téléchargements ; les titres retirés
  /// en sortent.
  DownloadBatch follow(List<Download> downloads) {
    final known = {for (final download in downloads) download.id};
    final kept = _ids.intersection(known);
    final waiting = {
      for (final download in downloads)
        if (download.status == DownloadStatus.waiting) download.id,
    };
    if (waiting.isEmpty) return DownloadBatch._(kept, finished: true);
    return DownloadBatch._(
      _finished ? waiting : {...kept, ...waiting},
      finished: false,
    );
  }

  /// Avancement du lot, avec la part reçue des titres en route ([progress]) ;
  /// `null` s'il est vide.
  DownloadSummary? summaryOf(
    List<Download> downloads,
    Map<DownloadId, double> progress,
  ) {
    var done = 0;
    var failed = 0;
    var received = 0.0;
    for (final download in downloads) {
      if (!_ids.contains(download.id)) continue;
      switch (download.status) {
        case DownloadStatus.done:
          done++;
        case DownloadStatus.failed || DownloadStatus.noRoom:
          failed++;
        case DownloadStatus.waiting:
          received += progress[download.id] ?? 0;
      }
    }
    final total = _ids.length;
    if (total == 0) return null;
    return DownloadSummary(
      total: total,
      done: done,
      failed: failed,
      fraction: (done + failed + received) / total,
    );
  }
}
