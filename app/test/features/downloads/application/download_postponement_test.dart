import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/downloads/application/download_manager.dart';
import 'package:ytmusic_client/features/downloads/application/download_storage.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';

import '../download_fakes.dart';
import '../download_samples.dart';

/// Téléchargements d'un serveur que YouTube bloque (ADR 0041).
void main() {
  late FakeDownloadStore store;
  late FakeTransfers transfers;
  late DownloadManager manager;

  setUp(() async {
    store = FakeDownloadStore([]);
    transfers = FakeTransfers();
    final vault = FakeVault();
    manager = DownloadManager(
      store: store,
      artworks: FakeDownloadArtworks(),
      transfers: transfers,
      vault: vault,
      storage: DownloadStorage(store: store, vault: vault, limit: () => null),
      clock: const SystemClock(),
      fetchImage: (_) async => null,
      postponement: Duration.zero,
    );
    await manager.open();
    await manager.request([getLucky, giveLife]);
  });

  Future<void> wait() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('should ask again by itself, once, what was postponed', () async {
    transfers
      ..tell(TransferPostponed(getLucky.id))
      ..tell(TransferPostponed(giveLife.id));
    await wait();

    expect(store.statusOf(getLucky.id), DownloadStatus.waiting);
    expect(transfers.asked, [
      getLucky.id,
      giveLife.id,
      getLucky.id,
      giveLife.id,
    ]);
    await manager.close();
  });

  test('should ask nothing more once closed', () async {
    transfers.tell(TransferPostponed(getLucky.id));
    await Future<void>.microtask(() {});
    await manager.close();
    await wait();

    expect(transfers.asked, [getLucky.id, giveLife.id]);
  });
}
