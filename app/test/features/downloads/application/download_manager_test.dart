import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/downloads/application/download_manager.dart';
import 'package:ytmusic_client/features/downloads/application/download_storage.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';

import '../download_fakes.dart';
import '../download_samples.dart';

final class _Clock implements Clock {
  @override
  DateTime now() => requested;
}

final class _Harness {
  new([List<Download> downloads = const []])
    : store = FakeDownloadStore(downloads);

  final FakeDownloadStore store;
  final transfers = FakeTransfers();
  final vault = FakeVault();
  final artworks = FakeDownloadArtworks();
  final fetched = <Uri>[];
  bool imagesReachable = true;
  int? limit;

  late final DownloadManager manager = DownloadManager(
    store: store,
    artworks: artworks,
    transfers: transfers,
    vault: vault,
    storage: DownloadStorage(store: store, vault: vault, limit: () => limit),
    clock: _Clock(),
    fetchImage: (uri) async {
      fetched.add(uri);
      return imagesReachable ? Uint8List.fromList([1]) : null;
    },
  );

  Future<void> open() async {
    await manager.open();
    await pumpEventQueue();
  }

  Future<void> tell(TransferEvent event) async {
    transfers.tell(event);
    await pumpEventQueue();
  }

  DownloadStatus? statusOf(DownloadTrack track) => store.statusOf(track.id);
}

Download _done(DownloadTrack track) =>
    downloadOf(track, status: DownloadStatus.done);

void main() {
  final id = getLucky.id;

  group('request', () {
    test('should ask for the tracks, then seal what is received', () async {
      final h = _Harness();
      await h.open();

      await h.manager.request([getLucky, giveLife, getLucky]);
      expect(h.transfers.asked, [id, giveLife.id]);
      expect(h.statusOf(getLucky), DownloadStatus.waiting);

      await h.tell(TransferReceived(id, '/tmp/audio'));
      expect(h.vault.sealed, {id: '/tmp/audio'});
      expect(h.statusOf(getLucky), DownloadStatus.done);
      expect(h.statusOf(giveLife), DownloadStatus.waiting);
    });

    test('should ask again only for what failed', () async {
      final h = _Harness([
        _done(getLucky),
        downloadOf(giveLife, status: DownloadStatus.failed),
      ]);
      await h.open();

      await h.manager.request([getLucky, giveLife]);

      expect(h.transfers.asked, [giveLife.id]);
      expect(h.statusOf(getLucky), DownloadStatus.done);
    });

    test('should keep the images of the track with it', () async {
      final h = _Harness();
      await h.open();
      await h.manager.request([getLucky, giveLife]);

      await h.tell(TransferReceived(id, '/tmp/a'));
      await h.tell(TransferReceived(giveLife.id, '/tmp/b'));

      expect(h.artworks.kept.keys.toSet(), getLucky.images);
      // La même pochette n'est demandée qu'une fois.
      expect(h.fetched, hasLength(getLucky.images.length));
    });
  });

  group('transfer outcomes', () {
    test('should show the progress until the end', () async {
      final h = _Harness();
      final seen = <Map<DownloadId, double>>[];
      h.manager.progress.listen(seen.add);
      await h.open();
      await h.manager.request([getLucky]);

      await h.tell(TransferProgress(id, 0.25));
      await h.tell(TransferReceived(id, '/tmp/a'));

      expect(seen, [
        {id: 0.25},
        isEmpty,
      ]);
    });

    test('should fail a track that is refused or cannot be kept', () async {
      final h = _Harness();
      await h.open();
      await h.manager.request([getLucky, giveLife]);

      await h.tell(TransferFailed(id));
      h.vault.full = true;
      await h.tell(TransferReceived(giveLife.id, '/tmp/b'));

      expect(h.statusOf(getLucky), DownloadStatus.failed);
      expect(h.statusOf(giveLife), DownloadStatus.failed);
    });

    test('should stop the batch once the storage limit is reached', () async {
      final h = _Harness()..limit = 30;
      h.vault.sizes[id] = 40;
      await h.open();
      await h.manager.request([getLucky, giveLife]);

      await h.tell(TransferReceived(id, '/tmp/a'));

      expect(h.statusOf(getLucky), DownloadStatus.noRoom);
      expect(h.statusOf(giveLife), DownloadStatus.noRoom);
      expect(h.vault.sealed, isEmpty);
      expect(h.transfers.running, isEmpty);

      // Redemandé une fois la limite relevée.
      h.limit = null;
      await h.manager.request([getLucky]);
      expect(h.statusOf(getLucky), DownloadStatus.waiting);
    });

    test('should wait for the network, then ask again', () async {
      final h = _Harness();
      await h.open();
      await h.manager.request([getLucky, giveLife]);

      await h.tell(TransferInterrupted(id));
      expect(h.statusOf(getLucky), DownloadStatus.waiting);

      await h.manager.resume();
      expect(h.transfers.asked, [id, giveLife.id, id]);
    });
  });

  group('open', () {
    test('should catch up with what happened while closed', () async {
      final h = _Harness([downloadOf(getLucky), downloadOf(giveLife)]);
      h.transfers
        ..missed.add(TransferReceived(id, '/tmp/a'))
        ..received[giveLife.id] = '/tmp/b';

      await h.open();

      expect(h.vault.sealed, {id: '/tmp/a', giveLife.id: '/tmp/b'});
      expect(h.statusOf(getLucky), DownloadStatus.done);
      expect(h.statusOf(giveLife), DownloadStatus.done);
      expect(h.transfers.asked, isEmpty);
    });

    test('should ask only for the transfers that were lost', () async {
      final h = _Harness([downloadOf(getLucky), downloadOf(giveLife)]);
      h.transfers.running.add(id);

      await h.open();

      expect(h.transfers.asked, [giveLife.id]);
    });

    test('should not ask twice for a track being sealed', () async {
      final h = _Harness([downloadOf(getLucky)]);
      h.vault.holding = Completer();
      h.transfers.missed.add(TransferReceived(id, '/tmp/a'));
      await h.open();

      await h.manager.resume();
      expect(h.transfers.asked, isEmpty);

      h.vault.holding!.complete();
      await pumpEventQueue();
      expect(h.statusOf(getLucky), DownloadStatus.done);
    });

    test('should fetch later the images it could not get', () async {
      final h = _Harness([_done(getLucky)])..imagesReachable = false;
      await h.open();
      expect(h.artworks.kept, isEmpty);

      h.imagesReachable = true;
      await h.manager.resume();
      await pumpEventQueue();
      expect(h.artworks.kept.keys.toSet(), getLucky.images);
    });
  });

  group('remove', () {
    test('should cancel the transfer and delete the audio', () async {
      final h = _Harness([_done(getLucky)]);
      h.vault.sealed[id] = '/tmp/a';
      await h.open();
      await h.manager.request([giveLife]);

      await h.manager.remove({id, giveLife.id});

      expect(h.transfers.canceled, [id, giveLife.id]);
      expect(h.vault.sealed, isEmpty);
      expect(await h.store.all(), isEmpty);
    });

    test('should not leave audio sealed after it was removed', () async {
      final h = _Harness();
      await h.open();
      await h.manager.request([getLucky]);
      h.vault.holding = Completer();
      await h.tell(TransferReceived(id, '/tmp/a'));

      await h.manager.remove({id});
      h.vault.holding!.complete();
      await pumpEventQueue();

      expect(h.vault.sealed, isEmpty);
      expect(h.statusOf(getLucky), isNull);
    });
  });

  group('audioOf', () {
    test('should open a downloaded track', () async {
      final h = _Harness([_done(getLucky)]);
      h.vault.sealed[id] = '/tmp/a';
      await h.open();

      expect((await h.manager.audioOf(id))?.length, 3);
      expect(await h.manager.audioOf(giveLife.id), isNull);
      expect(h.transfers.asked, isEmpty);
      expect((await h.store.all()).single.playedAt, requested);
    });

    test('should download again a track that is missing', () async {
      final h = _Harness([_done(getLucky)]);
      await h.open();

      expect(await h.manager.audioOf(id), isNull);
      await pumpEventQueue();

      expect(h.statusOf(getLucky), DownloadStatus.waiting);
      expect(h.transfers.asked, [id]);
    });

    test('should download again a track found corrupted', () async {
      final h = _Harness([_done(getLucky)]);
      h.vault.sealed[id] = '/tmp/a';
      await h.open();
      await h.manager.audioOf(id);

      h.vault.corrupt!();
      await pumpEventQueue();

      expect(h.vault.sealed, isEmpty);
      expect(h.transfers.asked, [id]);
    });
  });

  test('should let the transfers run once closed', () async {
    final h = _Harness();
    await h.open();
    await h.manager.request([getLucky]);

    await h.manager.close();
    await h.tell(TransferReceived(id, '/tmp/a'));

    expect(h.transfers.closed, isTrue);
    expect(h.transfers.canceled, isEmpty);
    expect(h.statusOf(getLucky), DownloadStatus.waiting);
  });
}
