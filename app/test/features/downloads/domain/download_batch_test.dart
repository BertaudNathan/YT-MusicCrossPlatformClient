import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_batch.dart';

import '../download_samples.dart';

void main() {
  test('should follow nothing before a track is asked for', () {
    final batch = DownloadBatch.empty.follow([
      downloadOf(getLucky, status: DownloadStatus.done),
    ]);

    expect(batch.summaryOf(const [], const {}), isNull);
  });

  test('should count the tracks asked for together, done or not', () {
    final waiting = [downloadOf(getLucky), downloadOf(giveLife)];
    var batch = DownloadBatch.empty.follow(waiting);
    final halfway = [
      downloadOf(getLucky, status: DownloadStatus.done),
      downloadOf(giveLife),
    ];
    batch = batch.follow(halfway);

    final summary = batch.summaryOf(halfway, {giveLife.id: 0.5})!;
    expect(
      (summary.total, summary.done, summary.failed, summary.finished),
      (2, 1, 0, false),
    );
    expect(summary.fraction, 0.75);
  });

  test('should keep a finished batch until a new track is asked for', () {
    final finished = [
      downloadOf(getLucky, status: DownloadStatus.done),
      downloadOf(giveLife, status: DownloadStatus.failed),
    ];
    final batch = DownloadBatch.empty
        .follow([downloadOf(getLucky), downloadOf(giveLife)])
        .follow(finished);

    final summary = batch.summaryOf(finished, const {})!;
    expect(
      (summary.total, summary.done, summary.failed, summary.finished),
      (2, 1, 1, true),
    );
    expect(summary.fraction, 1);

    final again = [
      downloadOf(getLucky, status: DownloadStatus.done),
      downloadOf(giveLife),
    ];
    final next = batch.follow(again).summaryOf(again, const {})!;
    expect((next.total, next.done), (1, 0));
  });

  test('should add a track asked for while others are on their way', () {
    final first = [downloadOf(getLucky)];
    final both = [downloadOf(getLucky), downloadOf(giveLife)];

    final summary = DownloadBatch.empty
        .follow(first)
        .follow(both)
        .summaryOf(both, const {})!;

    expect(summary.total, 2);
  });

  test('should forget a cancelled track', () {
    final batch = DownloadBatch.empty.follow([
      downloadOf(getLucky),
      downloadOf(giveLife),
    ]);
    final left = [downloadOf(giveLife)];

    expect(batch.follow(left).summaryOf(left, const {})!.total, 1);
    expect(batch.follow(const []).summaryOf(const [], const {}), isNull);
  });
}
