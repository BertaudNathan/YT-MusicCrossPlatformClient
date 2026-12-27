import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_batch.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';

import '../download_samples.dart';

final class _Harness {
  new() {
    addTearDown(container.dispose);
    container.listen(downloadSummaryProvider, (_, _) {});
  }

  final downloads = StreamController<List<Download>>.broadcast();
  final progress = StreamController<Map<DownloadId, double>>.broadcast();

  late final container = ProviderContainer(
    overrides: [
      downloadsProvider.overrideWith((ref) => downloads.stream),
      downloadProgressProvider.overrideWith((ref) => progress.stream),
    ],
  );

  DownloadSummary? get summary => container.read(downloadSummaryProvider);

  Future<void> tell(List<Download> now) async {
    downloads.add(now);
    await pumpEventQueue();
  }
}

void main() {
  test('should follow the batch as tracks arrive', () async {
    final h = _Harness();

    await h.tell([downloadOf(getLucky), downloadOf(giveLife)]);
    h.progress.add({getLucky.id: 0.5});
    await pumpEventQueue();
    expect((h.summary?.total, h.summary?.fraction), (2, 0.25));

    await h.tell([
      downloadOf(getLucky, status: DownloadStatus.done),
      downloadOf(giveLife, status: DownloadStatus.done),
    ]);
    expect((h.summary?.done, h.summary?.finished), (2, true));
  });

  test('should follow nothing when every download is removed', () async {
    final h = _Harness();
    await h.tell([downloadOf(getLucky)]);

    await h.tell(const []);

    expect(h.summary, isNull);
  });
}
