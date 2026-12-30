import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/stats/application/export_listening.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';

import '../stats_fakes.dart';

final class _Encoder implements ListeningExportEncoder {
  ListeningExport? export;

  @override
  ExportFile encode(ListeningExport export, ListeningExportFormat format) {
    this.export = export;
    return ExportFile(
      name: format.name,
      mimeType: 'text/plain',
      bytes: const [],
    );
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 30, 9);
  late MemoryListeningStore store;
  late _Encoder encoder;
  late FakeExportFileSaver saver;
  late ExportListening export;

  setUp(() {
    store = MemoryListeningStore();
    encoder = _Encoder();
    saver = FakeExportFileSaver();
    export = ExportListening(store, encoder, saver, clock: FixedClock(now));
  });

  Future<void> hear() async {
    await store.save(listeningOf(2, startedAt: DateTime.utc(2026, 3)));
    await store.save(listeningOf(1, startedAt: DateTime.utc(2025, 5)));
  }

  test('should export every kept year, oldest first', () async {
    await hear();

    final outcome = await export(ListeningExportFormat.json, title: 'Export');

    expect(outcome, ListeningExportOutcome.saved);
    expect(saver.saved.single.name, 'json');
    expect(saver.titles, ['Export']);
    expect(encoder.export?.exportedAt, now);
    expect(encoder.export?.events.map((e) => e.id), [
      eventIdOf(1),
      eventIdOf(2),
    ]);
    expect(encoder.export?.years.map((y) => (y.year, y.minutes)), [
      (2025, 3),
      (2026, 3),
    ]);
  });

  test('should save nothing without a listen', () async {
    expect(
      await export(ListeningExportFormat.json, title: 'Export'),
      ListeningExportOutcome.empty,
    );
    expect(saver.saved, isEmpty);
  });

  test('should tell a given up export from a failed one', () async {
    await hear();

    saver.answer = false;
    expect(
      await export(ListeningExportFormat.statsCsv, title: 'Export'),
      ListeningExportOutcome.cancelled,
    );
    saver.broken = true;
    expect(
      await export(ListeningExportFormat.statsCsv, title: 'Export'),
      ListeningExportOutcome.failed,
    );
  });
}
