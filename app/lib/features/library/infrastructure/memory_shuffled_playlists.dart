import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/shuffled_playlists.dart';

/// Le temps de la session, sans espace local (web).
final class MemoryShuffledPlaylists implements ShuffledPlaylists {
  final _shuffled = <LibraryId>{};

  @override
  Future<bool> isShuffled(LibraryId playlist) async =>
      _shuffled.contains(playlist);

  @override
  Future<void> setShuffled(
    LibraryId playlist, {
    required bool shuffled,
  }) async => shuffled ? _shuffled.add(playlist) : _shuffled.remove(playlist);
}
