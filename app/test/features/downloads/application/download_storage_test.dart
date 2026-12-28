import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/downloads/application/download_storage.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';

import '../download_fakes.dart';
import '../download_samples.dart';

final class _Harness {
  new(List<Download> downloads, {this.limit})
    : store = FakeDownloadStore(downloads) {
    for (final download in downloads) {
      vault.sealed[download.id] = 'audio';
      vault.sizes[download.id] = 40;
    }
  }

  final FakeDownloadStore store;
  final vault = FakeVault();
  int? limit;

  late final storage = DownloadStorage(
    store: store,
    vault: vault,
    limit: () => limit,
  );
}

void main() {
  final lucky = getLucky.id;
  final life = giveLife.id;
  Download done(DownloadTrack track) =>
      downloadOf(track, status: DownloadStatus.done);

  test('should count only the audio of the downloaded tracks', () async {
    final h = _Harness([done(getLucky), downloadOf(giveLife)]);

    expect(await h.storage.used(), 40);
  });

  test('should keep a track that fits', () async {
    final h = _Harness([done(getLucky), downloadOf(giveLife)], limit: 80);

    expect(await h.storage.keep(life), isEmpty);
    expect(h.store.statusOf(life), DownloadStatus.done);
    expect(h.store.statusOf(lucky), DownloadStatus.done);
  });

  test('should replace an older track to respect the limit', () async {
    final h = _Harness([
      done(getLucky),
      downloadOf(giveLife, minutes: 5),
    ], limit: 60);

    expect(await h.storage.keep(life), isEmpty);
    expect(h.store.statusOf(lucky), isNull);
    expect(h.vault.sealed.keys, [life]);
  });

  test('should refuse what does not fit, and the rest of its batch', () async {
    final h = _Harness([downloadOf(getLucky), downloadOf(giveLife)], limit: 30);

    expect(await h.storage.keep(lucky), {lucky, life});
    expect(h.store.statusOf(lucky), DownloadStatus.noRoom);
    expect(h.store.statusOf(life), DownloadStatus.noRoom);
    expect(h.vault.sealed.keys, [life]);
  });

  test('should let a later request try', () async {
    final h = _Harness([
      downloadOf(getLucky),
      downloadOf(giveLife, minutes: 5),
    ], limit: 30);

    expect(await h.storage.keep(lucky), {lucky});
    expect(h.store.statusOf(life), DownloadStatus.waiting);
  });

  test('should not count two tracks received together as one', () async {
    final h = _Harness([downloadOf(getLucky), downloadOf(giveLife)], limit: 60);

    await Future.wait([h.storage.keep(lucky), h.storage.keep(life)]);

    expect(await h.storage.used(), 40);
  });

  test('should tell what a lower limit would remove', () async {
    final h = _Harness([done(getLucky), done(giveLife)]);

    expect(await h.storage.excessOver(60), hasLength(1));
    expect(await h.storage.excessOver(null), isEmpty);
    expect(await h.storage.used(), 80);
  });
}
