import 'package:ytmusic_client/features/library/domain/library_id.dart';

/// Playlists que « Lire » lance en aléatoire : un choix par playlist, retrouvé
/// après une relance (US-PLAYLIST-06).
abstract interface class ShuffledPlaylists {
  /// En aléatoire ? Dans l'ordre par défaut.
  Future<bool> isShuffled(LibraryId playlist);

  Future<void> setShuffled(LibraryId playlist, {required bool shuffled});
}
