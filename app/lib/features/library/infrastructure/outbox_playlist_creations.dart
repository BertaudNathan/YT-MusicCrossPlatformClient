import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/change_ids.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_draft_payload.dart';

/// Créations mises dans la file d'envoi de l'espace du compte, sous une clé
/// propre à chacune. Le détail garde la playlist et son image (sans
/// métadonnées) jusqu'à l'envoi, dans la base chiffrée.
final class OutboxPlaylistCreations implements PlaylistCreations {
  const new(this._outbox, this._clock, {this.newKey = newCreationKey});

  final Outbox _outbox;
  final Clock _clock;

  /// Clé d'une nouvelle création.
  final String Function() newKey;

  @override
  Future<void> create(PlaylistDraft draft) => _outbox.put(
    operation: playlistCreationOperation,
    target: newKey(),
    payload: playlistDraftPayload(draft),
    at: _clock.now(),
  );

  @override
  Stream<List<PendingPlaylist>> watchPending() => _outbox.watch().map(
    (changes) => [
      for (final change in changes)
        if (!change.failed && change.operation == playlistCreationOperation)
          ?pendingPlaylistOf(change),
    ],
  );
}

/// Création relue dans une modification de la file ; `null` si elle est
/// illisible ou invalide.
PendingPlaylist? pendingPlaylistOf(PendingChange change) {
  final draft = playlistDraftOf(change.payload);
  return draft == null
      ? null
      : PendingPlaylist(key: change.target, draft: draft);
}
