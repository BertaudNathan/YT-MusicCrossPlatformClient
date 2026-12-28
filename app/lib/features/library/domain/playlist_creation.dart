import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

/// Genre de modification de la file d'envoi : créer une playlist.
const playlistCreationOperation = 'playlist.create';

/// Playlist créée sur l'appareil, pas encore enregistrée par le compte
/// (US-PLAYLIST-01). [key] l'identifie jusqu'à son envoi : le serveur la
/// retient, pour qu'un rejeu ne crée pas deux playlists.
@immutable
final class PendingPlaylist {
  const new({required this.key, required this.draft});

  final String key;
  final PlaylistDraft draft;
}

/// Créations de playlists : gardées sur l'appareil, même hors-ligne, puis
/// envoyées au compte.
abstract interface class PlaylistCreations {
  Future<void> create(PlaylistDraft draft);

  /// Créations pas encore envoyées ni refusées, dans l'ordre, puis à chaque
  /// changement.
  Stream<List<PendingPlaylist>> watchPending();
}
