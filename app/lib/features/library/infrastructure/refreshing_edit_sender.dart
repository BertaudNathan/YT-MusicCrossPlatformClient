import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';

/// Rafraîchit une playlist ouverte juste avant d'envoyer sa modification
/// (ADR 0025). La modification, encore en attente, reste appliquée ; l'envoi
/// n'a lieu qu'ensuite, pour que la réponse ne l'ignore pas.
final class RefreshingEditSender implements ChangeSender {
  const new(this._sender, this._playlists);

  /// Plusieurs modifications à la suite ne la relisent qu'une fois.
  static const _within = Duration(minutes: 1);

  final ChangeSender _sender;
  final PlaylistRepository _playlists;

  @override
  Future<SendOutcome> send(PendingChange change) async {
    if (playlistEditOf(change)?.id case final id?) await _refresh(id);
    return await _sender.send(change);
  }

  /// Un échec ne retient pas l'envoi, qui dira ce qui ne va pas.
  Future<void> _refresh(LibraryId id) async {
    if (await _playlists.watch(id).first == null) return;
    if (await _playlists.isRecent(id, within: _within)) return;
    await _playlists.sync(id);
  }
}
