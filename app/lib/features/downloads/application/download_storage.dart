import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/domain/download_room.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';
import 'package:ytmusic_client/features/downloads/domain/download_vault.dart';

/// Place occupée par les téléchargements d'un compte, tenue sous la limite
/// choisie (US-OFFLINE-04).
final class DownloadStorage {
  new({required this._store, required this._vault, required this._limit});

  final DownloadStore _store;
  final DownloadVault _vault;

  /// Octets au plus, relus à chaque titre ; `null` sans limite.
  final int? Function() _limit;

  /// Un titre à la fois : deux reçus ensemble prendraient la même place.
  Future<void> _last = Future.value();

  /// Octets d'audio des titres téléchargés.
  Future<int> used() async {
    final sizes = await _vault.sizesOf([for (final d in await _done()) d.id]);
    return sizes.values.fold<int>(0, (sum, size) => sum + size);
  }

  /// Titres qu'une limite de [limit] octets ferait retirer.
  Future<Set<DownloadId>> excessOver(int? limit) async {
    final done = await _done();
    final sizes = await _vault.sizesOf([for (final d in done) d.id]);
    return evictionsFor(done, sizes: sizes, limit: limit) ?? const {};
  }

  /// Garde le titre [id], chiffré à l'instant, à la place des moins récemment
  /// écoutés s'il le faut. S'il ne tient pas, il est refusé, avec les titres
  /// encore attendus qui ne tiendraient pas mieux ; rend les refusés.
  Future<Set<DownloadId>> keep(DownloadId id) {
    final turn = _last.then((_) => _keep(id));
    _last = turn.then((_) {}, onError: (_, _) {});
    return turn;
  }

  Future<Set<DownloadId>> _keep(DownloadId id) async {
    final all = await _store.all();
    final incoming = all.where((d) => d.id == id).firstOrNull;
    // Retiré entre-temps : au gestionnaire d'effacer son audio.
    if (incoming == null) return const {};
    final done = [
      for (final download in all)
        if (download.id != id && download.status == DownloadStatus.done)
          download,
    ];
    final evicted = evictionsFor(
      done,
      sizes: await _vault.sizesOf([id, for (final d in done) d.id]),
      limit: _limit(),
      incoming: incoming,
    );
    if (evicted == null) return await _refuse(incoming, all);
    if (evicted.isNotEmpty) {
      await _store.remove(evicted);
      await _vault.delete(evicted);
    }
    await _store.mark(id, DownloadStatus.done);
    return const {};
  }

  /// Les titres demandés en même temps ou avant n'ont pas plus de place à
  /// prendre : les recevoir gaspillerait le réseau.
  Future<Set<DownloadId>> _refuse(Download refused, List<Download> all) async {
    final ids = {
      refused.id,
      for (final download in all)
        if (download.status == DownloadStatus.waiting &&
            !download.requestedAt.isAfter(refused.requestedAt))
          download.id,
    };
    for (final id in ids) {
      await _store.mark(id, DownloadStatus.noRoom);
    }
    await _vault.delete([refused.id]);
    return ids;
  }

  Future<List<Download>> _done() async => [
    for (final download in await _store.all())
      if (download.status == DownloadStatus.done) download,
  ];
}
