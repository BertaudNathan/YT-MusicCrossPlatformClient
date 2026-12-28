import 'dart:async';
import 'dart:typed_data';

import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_notifications.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';
import 'package:ytmusic_client/features/downloads/domain/download_vault.dart';

/// Téléchargements en mémoire.
final class FakeDownloadStore implements DownloadStore {
  new([List<Download> downloads = const []]) {
    for (final download in downloads) {
      _byId[download.id] = download;
    }
  }

  final _byId = <DownloadId, Download>{};
  final _changes = StreamController<void>.broadcast(sync: true);

  List<Download> get _all => [..._byId.values];

  /// État de [id], ou `null` s'il n'est pas téléchargé.
  DownloadStatus? statusOf(DownloadId id) => _byId[id]?.status;

  @override
  Stream<List<Download>> watch() async* {
    yield _all;
    yield* _changes.stream.map((_) => _all);
  }

  @override
  Future<List<Download>> all() async => _all;

  @override
  Future<void> save(List<Download> downloads) async {
    for (final download in downloads) {
      _byId[download.id] = download;
    }
    _changes.add(null);
  }

  @override
  Future<void> mark(DownloadId id, DownloadStatus status) async {
    final download = _byId[id];
    if (download == null) return;
    _byId[id] = download.withStatus(status);
    _changes.add(null);
  }

  @override
  Future<void> markPlayed(DownloadId id, DateTime at) async {
    final download = _byId[id];
    if (download == null) return;
    _byId[id] = download.playedOn(at);
    _changes.add(null);
  }

  @override
  Future<void> remove(Set<DownloadId> ids) async {
    ids.forEach(_byId.remove);
    _changes.add(null);
  }
}

/// Images en mémoire.
final class FakeDownloadArtworks implements DownloadArtworks {
  final kept = <Uri, Uint8List>{};
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Stream<Set<Uri>> watch() async* {
    yield {...kept.keys};
    yield* _changes.stream.map((_) => {...kept.keys});
  }

  @override
  Future<Uint8List?> imageOf(Uri uri) async => kept[uri];

  @override
  Future<void> keep(Uri uri, Uint8List image) async {
    kept[uri] = image;
    _changes.add(null);
  }
}

/// Transferts pilotés par le test.
final class FakeTransfers implements DownloadTransfers {
  final _events = StreamController<TransferEvent>.broadcast(sync: true);

  /// Demandes, dans l'ordre.
  final asked = <DownloadId>[];
  final running = <DownloadId>{};
  final received = <DownloadId, String>{};
  final canceled = <DownloadId>[];

  /// Dernier choix du réseau, `null` avant tout choix.
  bool? wifiOnly;

  /// Envoyés dès [start] : ce qui s'est passé app fermée.
  final missed = <TransferEvent>[];
  bool closed = false;

  void tell(TransferEvent event) {
    running.remove(event.id);
    _events.add(event);
  }

  @override
  Stream<TransferEvent> get events => _events.stream;

  @override
  Future<void> start() async => missed.forEach(tell);

  @override
  Future<void> enqueue(List<DownloadId> ids) async {
    asked.addAll(ids);
    running.addAll(ids);
  }

  @override
  Future<void> useWifiOnly({required bool only}) async => wifiOnly = only;

  @override
  Future<Set<DownloadId>> active() async => {...running};

  @override
  Future<String?> receivedPathOf(DownloadId id) async => received[id];

  @override
  Future<void> cancel(Iterable<DownloadId> ids) async {
    canceled.addAll(ids);
    running.removeAll(ids);
  }

  @override
  Future<void> close() async => closed = true;
}

/// Audio en mémoire.
final class FakeAudio implements DownloadedAudio {
  const new(this.bytes);

  final List<int> bytes;

  @override
  int get length => bytes.length;

  @override
  String get contentType => 'audio/webm';

  @override
  Stream<Uint8List> read(int start, int end) =>
      Stream.value(Uint8List.fromList(bytes.sublist(start, end)));
}

/// Coffre en mémoire : retient ce qui a été chiffré.
final class FakeVault implements DownloadVault {
  final sealed = <DownloadId, String>{};

  /// Octets de chaque titre chiffré ; aucun sans précision.
  final sizes = <DownloadId, int>{};
  bool full = false;

  /// Retient le chiffrement jusqu'à sa fin.
  Completer<void>? holding;
  void Function()? corrupt;

  @override
  Future<bool> seal(DownloadId id, String path) async {
    await holding?.future;
    if (full) return false;
    sealed[id] = path;
    return true;
  }

  @override
  Future<DownloadedAudio?> open(
    DownloadId id, {
    required void Function() onCorrupted,
  }) async {
    corrupt = onCorrupted;
    return sealed.containsKey(id) ? const FakeAudio([1, 2, 3]) : null;
  }

  @override
  Future<Map<DownloadId, int>> sizesOf(Iterable<DownloadId> ids) async => {
    for (final id in ids)
      if (sealed.containsKey(id)) id: sizes[id] ?? 0,
  };

  @override
  Future<void> delete(Iterable<DownloadId> ids) async =>
      ids.forEach(sealed.remove);
}

/// Notifications retenues dans l'ordre ; `null` pour un retrait.
final class FakeNotifications implements DownloadNotifications {
  final shown = <ProgressNotice?>[];
  final taps = StreamController<void>.broadcast();

  @override
  Future<void> show(ProgressNotice notice) async => shown.add(notice);

  @override
  Future<void> clear() async => shown.add(null);

  @override
  Stream<void> get opened => taps.stream;
}
