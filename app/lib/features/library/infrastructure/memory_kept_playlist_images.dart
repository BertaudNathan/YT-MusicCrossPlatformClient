import 'dart:async';

import 'package:ytmusic_client/features/library/domain/kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

/// Images gardées le temps de la session, quand l'appareil n'a pas d'espace
/// local chiffré (web, ADR 0006) : rien n'est écrit.
final class MemoryKeptPlaylistImages implements KeptPlaylistImages {
  final _changes = StreamController<void>.broadcast();
  final _images = <LibraryId, PlaylistImage>{};

  @override
  Stream<Map<LibraryId, PlaylistImage>> watch() async* {
    // L'état courant est donné dès l'abonnement, puis à chaque changement.
    final changes = _changes.stream.map((_) => Map.of(_images));
    yield Map.of(_images);
    yield* changes;
  }

  @override
  Future<void> keep(LibraryId id, PlaylistImage image) async {
    _images[id] = image;
    _changes.add(null);
  }

  @override
  Future<void> forget(LibraryId id) async {
    _images.remove(id);
    _changes.add(null);
  }
}
