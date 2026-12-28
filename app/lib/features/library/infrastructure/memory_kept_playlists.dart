import 'dart:async';

import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

/// Playlists gardées le temps de la session, quand l'appareil n'a pas
/// d'espace local chiffré (web, ADR 0006) : rien n'est écrit.
final class MemoryKeptPlaylists implements KeptPlaylists {
  final _changes = StreamController<LibraryId>.broadcast();
  final _playlists = <LibraryId, PlaylistDetails>{};

  @override
  Stream<PlaylistDetails?> watch(LibraryId id) {
    // L'état courant est donné dès l'abonnement, sans manquer de changement.
    StreamSubscription<LibraryId>? changes;
    late final StreamController<PlaylistDetails?> watcher;
    watcher = StreamController(
      onListen: () {
        watcher.add(_playlists[id]);
        changes = _changes.stream
            .where((changed) => changed == id)
            .listen((_) => watcher.add(_playlists[id]));
      },
      onCancel: () => changes?.cancel(),
    );
    return watcher.stream;
  }

  @override
  Future<void> keep(PlaylistDetails details) async {
    _playlists[details.playlist.id] = details;
    _changes.add(details.playlist.id);
  }

  @override
  Future<void> forget(LibraryId id) async {
    _playlists.remove(id);
    _changes.add(id);
  }
}
