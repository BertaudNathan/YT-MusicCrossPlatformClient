import 'dart:async';

import 'package:ytmusic_client/features/downloads/domain/download_id.dart';

/// Part reçue des titres en cours de téléchargement, de 0 à 1.
final class DownloadProgress {
  final _parts = <DownloadId, double>{};
  final _changes = StreamController<Map<DownloadId, double>>.broadcast();

  /// Toutes les parts, à chaque changement.
  Stream<Map<DownloadId, double>> get changes => _changes.stream;

  void update(DownloadId id, double fraction) {
    _parts[id] = fraction;
    _tell();
  }

  /// Oublie ces titres, finis ou retirés.
  void forget(Set<DownloadId> ids) {
    final before = _parts.length;
    ids.forEach(_parts.remove);
    if (_parts.length != before) _tell();
  }

  Future<void> close() => _changes.close();

  void _tell() {
    if (!_changes.isClosed) _changes.add(Map.unmodifiable(_parts));
  }
}
