import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

/// Issue d'un export.
enum ListeningExportOutcome { saved, cancelled, empty, failed }

/// Exporte l'historique d'écoute et les statistiques du compte connecté
/// (US-PRIVACY-03) : tout se passe sur l'appareil.
final class ExportListening {
  const new(this._store, this._encoder, this._saver, {required this._clock});

  final ListeningStore _store;
  final ListeningExportEncoder _encoder;
  final ExportFileSaver _saver;
  final Clock _clock;

  /// Exporte en [format] ; [title] est celui de la fenêtre d'enregistrement.
  Future<ListeningExportOutcome> call(
    ListeningExportFormat format, {
    required String title,
  }) async {
    try {
      final export = await _collect();
      if (export.events.isEmpty) return ListeningExportOutcome.empty;
      return await _saver.save(_encoder.encode(export, format), title: title)
          ? ListeningExportOutcome.saved
          : ListeningExportOutcome.cancelled;
      // Une base fermée lève une StateError, pas une Exception.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return ListeningExportOutcome.failed;
    }
  }

  Future<ListeningExport> _collect() async {
    final kept = [...await _store.years()]..sort();
    final events = <ListeningEvent>[];
    final years = <YearlyStats>[];
    for (final year in kept) {
      final heard = await _store.ofYear(year);
      events.addAll(heard);
      years.add(const YearlyStatsCalculator()(year, heard));
    }
    return ListeningExport(
      exportedAt: _clock.now().toUtc(),
      events: events,
      years: years,
    );
  }
}
