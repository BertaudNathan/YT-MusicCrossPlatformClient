import 'dart:async';
import 'dart:typed_data';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/downloads/application/download_progress.dart';
import 'package:ytmusic_client/features/downloads/application/download_storage.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';
import 'package:ytmusic_client/features/downloads/domain/download_transfers.dart';
import 'package:ytmusic_client/features/downloads/domain/download_vault.dart';

/// Téléchargements d'un compte (US-OFFLINE-02) : demande l'audio, le chiffre
/// dès qu'il est reçu, et rattrape au retour de l'app ou du réseau ce qui
/// n'a pas abouti.
final class DownloadManager {
  new({
    required this._store,
    required this._artworks,
    required this._transfers,
    required this._vault,
    required this.storage,
    required this._clock,
    required this._fetchImage,
  });

  final DownloadStore _store;
  final DownloadArtworks _artworks;
  final DownloadTransfers _transfers;
  final DownloadVault _vault;
  final Clock _clock;

  /// Place occupée, tenue sous la limite choisie.
  final DownloadStorage storage;

  /// Image à cette adresse, ou `null` si elle est hors d'atteinte.
  final Future<Uint8List?> Function(Uri uri) _fetchImage;

  final _progress = DownloadProgress();
  StreamSubscription<TransferEvent>? _events;

  /// Titres reçus, en train d'être chiffrés : ni à redemander ni à chiffrer
  /// deux fois.
  final _sealing = <DownloadId>{};

  /// Dernière opération de la file : une demande et une reprise simultanées
  /// demanderaient le même titre deux fois.
  Future<void> _last = Future.value();
  Future<void> _lastImages = Future.value();
  bool _closed = false;

  /// Part reçue des titres en cours de téléchargement.
  Stream<Map<DownloadId, double>> get progress => _progress.changes;

  /// Suit les transferts et rattrape ce qui s'est passé app fermée.
  Future<void> open() async {
    _events = _transfers.events.listen(
      // Compte changé en cours de route : sa base est déjà fermée.
      (event) => _on(event).catchError((_) {}, test: (_) => _closed),
    );
    await _transfers.start();
    await resume();
  }

  /// Télécharge [tracks], sauf ceux déjà gardés ou demandés.
  Future<void> request(List<DownloadTrack> tracks) => _inTurn(() async {
    final known = {
      for (final download in await _store.all())
        if (download.status case DownloadStatus.waiting || DownloadStatus.done)
          download.id,
    };
    final wanted = [
      for (final track in tracks)
        if (known.add(track.id)) track,
    ];
    if (wanted.isEmpty) return;
    final now = _clock.now();
    await _store.save([
      for (final track in wanted)
        Download(
          track: track,
          status: DownloadStatus.waiting,
          requestedAt: now,
        ),
    ]);
    await _transfers.enqueue([for (final track in wanted) track.id]);
  });

  /// Retire ces téléchargements de l'appareil, finis ou en cours.
  Future<void> remove(Set<DownloadId> ids) => _inTurn(() async {
    await _store.remove(ids);
    await _transfers.cancel(ids);
    await _vault.delete(ids);
    _progress.forget(ids);
  });

  /// Redemande ce qui attend sans être en route : au lancement et au retour
  /// du réseau.
  Future<void> resume() => _inTurn(() async {
    final active = await _transfers.active();
    for (final id in await _waiting()) {
      if (await _transfers.receivedPathOf(id) case final path?) {
        await _seal(id, path);
      }
    }
    // Relu : un titre a pu finir entre-temps.
    final lost = [
      for (final id in await _waiting())
        if (!active.contains(id) && !_sealing.contains(id)) id,
    ];
    if (lost.isNotEmpty) await _transfers.enqueue(lost);
    keepImages();
  });

  /// Audio du titre [id] s'il est téléchargé. Un fichier perdu ou modifié
  /// est redemandé.
  Future<DownloadedAudio?> audioOf(DownloadId id) async {
    final download = (await _store.all()).where((d) => d.id == id).firstOrNull;
    if (download?.status != DownloadStatus.done) return null;
    void again() => unawaited(_downloadAgain(id));
    final audio = await _vault.open(id, onCorrupted: again);
    if (audio == null) {
      again();
    } else {
      // La lecture n'attend pas cette note, et ne dépend pas d'elle.
      unawaited(_store.markPlayed(id, _clock.now()).onError((_, _) {}));
    }
    return audio;
  }

  /// Arrête le suivi ; les transferts continuent.
  Future<void> close() async {
    _closed = true;
    await _events?.cancel();
    await _transfers.close();
    await _progress.close();
  }

  Future<void> _downloadAgain(DownloadId id) async {
    await _store.mark(id, DownloadStatus.waiting);
    await _vault.delete([id]);
    await resume();
  }

  Future<void> _on(TransferEvent event) async {
    switch (event) {
      case TransferProgress(:final id, :final fraction):
        _progress.update(id, fraction);
      case TransferReceived(:final id, :final path):
        await _seal(id, path);
      case TransferInterrupted(:final id):
        _progress.forget({id});
      case TransferFailed(:final id):
        await _store.mark(id, DownloadStatus.failed);
        _progress.forget({id});
    }
  }

  Future<void> _seal(DownloadId id, String path) async {
    if (_closed || !_sealing.add(id)) return;
    final sealed = await _vault.seal(id, path);
    // Compte changé pendant le chiffrement : sa base est fermée. Au prochain
    // lancement, le titre attend encore et sera redemandé.
    if (_closed) return;
    if (!sealed) await _store.mark(id, DownloadStatus.failed);
    final refused = sealed ? await storage.keep(id) : const <DownloadId>{};
    // Retiré pendant le chiffrement : son audio ne doit pas rester.
    final removed = (await _store.all()).every((d) => d.id != id);
    if (removed) await _vault.delete([id]);
    // Un titre déjà reçu, en train d'être chiffré, garde sa chance.
    await _transfers.cancel(refused.difference(_sealing));
    _sealing.remove(id);
    _progress.forget({id, ...refused});
    if (sealed && refused.isEmpty && !removed) keepImages();
  }

  Future<List<DownloadId>> _waiting() async => [
    for (final download in await _store.all())
      if (download.status == DownloadStatus.waiting) download.id,
  ];

  /// Garde les images des titres téléchargés qui n'en ont pas encore, un
  /// passage à la fois ; ce qui manque encore le sera au suivant.
  void keepImages() {
    _lastImages = _lastImages
        .then((_) => _closed ? null : _fetchImages())
        .onError((_, _) {});
  }

  Future<void> _fetchImages() async {
    final downloads = await _store.all();
    final kept = await _artworks.watch().first;
    final missing = {
      for (final download in downloads)
        if (download.status == DownloadStatus.done) ...download.track.images,
    }.difference(kept);
    for (final uri in missing) {
      final image = await _fetchImage(uri);
      if (_closed) return;
      if (image != null) await _artworks.keep(uri, image);
    }
  }

  Future<void> _inTurn(Future<void> Function() action) {
    final turn = _last.then((_) => _closed ? null : action());
    // Une opération en échec ne bloque pas les suivantes.
    _last = turn.onError((_, _) {});
    return turn;
  }
}
