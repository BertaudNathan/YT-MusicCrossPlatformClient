import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

/// Images choisies sur l'appareil pour les playlists du compte, gardées dans
/// l'espace du compte (ADR 0022) : montrées même si YouTube les refuse ou ne
/// les montre pas.
abstract interface class KeptPlaylistImages {
  /// Images gardées dès l'abonnement, puis à chaque changement.
  Stream<Map<LibraryId, PlaylistImage>> watch();

  /// Garde [image] pour la playlist [id], à la place de la précédente.
  Future<void> keep(LibraryId id, PlaylistImage image);

  /// Oublie l'image de la playlist [id].
  Future<void> forget(LibraryId id);
}
