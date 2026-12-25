import 'dart:convert';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_draft_payload.dart';

/// Ce que l'appareil garde des playlists du compte.
typedef KeptPlaylistStores = ({
  KeptLibrary library,
  KeptPlaylists playlists,
  KeptPlaylistImages images,
});

/// Modifications mises dans la file d'envoi de l'espace du compte, puis
/// appliquées à ce que l'appareil garde : une synchronisation entre les deux
/// les retrouve dans la file.
final class OutboxPlaylistEdits implements PlaylistEdits {
  const new(this._outbox, this._clock, this._kept);

  final Outbox _outbox;
  final Clock _clock;
  final KeptPlaylistStores _kept;

  @override
  Future<void> update(LibraryId id, PlaylistDraft draft) async {
    final update = PlaylistUpdate(id: id, draft: await _withImage(id, draft));
    await _outbox.put(
      operation: playlistUpdateOperation,
      target: id.value,
      payload: playlistDraftPayload(update.draft),
      at: _clock.now(),
    );
    if (draft.image case final image?) await _kept.images.keep(id, image);
    await _apply(update);
  }

  @override
  Future<void> delete(LibraryPlaylist playlist) async {
    final id = playlist.id;
    await _dropUpdate(id);
    await _outbox.put(
      operation: playlistDeletionOperation,
      target: id.value,
      payload: jsonEncode({'title': playlist.title}),
      at: _clock.now(),
    );
    await _kept.images.forget(id);
    await _apply(PlaylistDeletion(id: id, title: playlist.title));
  }

  @override
  Future<List<PlaylistEdit>> pending() async => [
    for (final change in await _outbox.pending()) ?playlistEditOf(change),
  ];

  /// La file ne garde que la dernière modification d'une playlist : elle
  /// reprend l'image pas encore envoyée de celle qu'elle remplace.
  Future<PlaylistDraft> _withImage(LibraryId id, PlaylistDraft draft) async {
    if (draft.image != null) return draft;
    final waiting = (await pending()).whereType<PlaylistUpdate>();
    final replaced = waiting.where((update) => update.id == id).firstOrNull;
    return PlaylistDraft(
      title: draft.title,
      description: draft.description,
      visibility: draft.visibility,
      image: replaced?.draft.image,
    );
  }

  /// Modifier une playlist avant de la supprimer ne sert à rien, même si la
  /// modification a été refusée.
  Future<void> _dropUpdate(LibraryId id) async {
    for (final change in await _outbox.watch().first) {
      if (change.operation == playlistUpdateOperation &&
          change.target == id.value) {
        await _outbox.remove(change.id);
      }
    }
  }

  Future<void> _apply(PlaylistEdit edit) async {
    final library = await _kept.library.watch().first;
    if (library != null) await _kept.library.keep(library.edited([edit]));
    final open = await _kept.playlists.watch(edit.id).first;
    if (open == null) return;
    final edited = open.edited([edit]);
    await (edited == null
        ? _kept.playlists.forget(edit.id)
        : _kept.playlists.keep(edited));
  }
}

/// Modification de playlist relue dans la file, revalidée comme toute entrée
/// externe ; `null` si elle est illisible ou d'un autre genre.
PlaylistEdit? playlistEditOf(PendingChange change) {
  final id = libraryIdOf(LibraryItemKind.playlist, change.target);
  if (id == null) return null;
  switch (change.operation) {
    case playlistUpdateOperation:
      final draft = playlistDraftOf(change.payload);
      return draft == null ? null : PlaylistUpdate(id: id, draft: draft);
    case playlistDeletionOperation:
      final title = _titleOf(change.payload);
      return title == null ? null : PlaylistDeletion(id: id, title: title);
  }
  return null;
}

String? _titleOf(String payload) {
  try {
    if (jsonDecode(payload) case {'title': final String title}) return title;
  } on FormatException {
    return null;
  }
  return null;
}
