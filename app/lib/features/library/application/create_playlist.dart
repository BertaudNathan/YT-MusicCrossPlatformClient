import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

/// Crée une playlist (US-PLAYLIST-01) : gardée tout de suite sur l'appareil,
/// même hors-ligne, puis envoyée au compte.
final class CreatePlaylist {
  const new(this._creations);

  final PlaylistCreations _creations;

  Future<void> call(PlaylistDraft draft) => _creations.create(draft);
}
