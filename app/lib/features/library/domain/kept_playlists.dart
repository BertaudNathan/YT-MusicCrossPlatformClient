import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

/// Playlists ouvertes, gardées sur l'appareil dans l'espace du compte
/// (ADR 0006) : lisibles sans réseau (US-PLAYLIST-06).
abstract interface class KeptPlaylists {
  /// Playlist [id] gardée dès l'abonnement, puis à chaque changement ;
  /// `null` si elle n'est pas gardée.
  Stream<PlaylistDetails?> watch(LibraryId id);

  /// Remplace la playlist gardée par [details], en une fois.
  Future<void> keep(PlaylistDetails details);

  /// Oublie la playlist [id] : elle n'existe plus.
  Future<void> forget(LibraryId id);
}
