import 'dart:async';
import 'dart:typed_data';

import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_store.dart';

/// Images des titres téléchargés, gardées avec eux pour les voir sans réseau.
final class DownloadImages {
  new(this._store, this._artworks, this._fetchImage);

  final DownloadStore _store;
  final DownloadArtworks _artworks;

  /// Image à cette adresse, ou `null` si elle est hors d'atteinte.
  final Future<Uint8List?> Function(Uri uri) _fetchImage;

  Future<void> _last = Future.value();
  bool _closed = false;

  /// Garde les images des titres téléchargés qui n'en ont pas encore, un
  /// passage à la fois ; ce qui manque encore le sera au suivant.
  void keep() {
    _last = _last
        .then((_) => _closed ? null : _fetchMissing())
        .onError((_, _) {});
  }

  /// Ne garde plus rien : la base de l'espace se ferme.
  void close() => _closed = true;

  Future<void> _fetchMissing() async {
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
}
