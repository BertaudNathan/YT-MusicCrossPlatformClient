import 'dart:convert';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/domain/edited_playlists.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_draft_payload.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_track_payload.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_track_queue.dart';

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

  PlaylistTrackQueue get _queue => PlaylistTrackQueue(_outbox, _clock);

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
    await _dropEditsOf(id);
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
  Future<int> addAll(
    LibraryPlaylist playlist,
    List<PlaylistTrack> tracks,
  ) async {
    final id = playlist.id;
    final open = await _kept.playlists.watch(id).first;
    final shown = {
      for (final track in open?.tracks ?? const <PlaylistTrack>[]) track.id,
    };
    // Dernier ajout ou retrait de chaque titre.
    final last = {
      for (final (:change, :edit) in await _queue.of(id))
        if (edit is! PlaylistMove) edit.track.id: change,
    };
    final seen = <LibraryId>{};
    final additions = [
      for (final track in tracks)
        if (seen.add(track.id) &&
            _isMissing(last[track.id], shown: shown.contains(track.id)))
          PlaylistAddition(
            id: id,
            title: playlist.title,
            // Sa ligne dans la playlist d'où il vient n'est pas la sienne ici.
            track: track.onRow(null),
          ),
    ];
    await _queue.addAll(additions);
    await _applyAll(id, [
      for (final addition in additions)
        if (!shown.contains(addition.track.id)) addition,
    ]);
    return additions.length;
  }

  /// Vrai si un titre manque à la playlist, vu sa dernière modification
  /// [last]. Un ajout refusé est encore montré ici, mais pas sur le compte.
  static bool _isMissing(PendingChange? last, {required bool shown}) {
    final added = last?.operation == playlistAdditionOperation;
    return added ? last!.failed : !shown;
  }

  @override
  Future<void> arrange(List<PlaylistTrackEdit> edits) async {
    if (edits.isEmpty) return;
    await _queue.addAll(edits);
    await _applyAll(edits.first.id, edits);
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

  /// Modifier ou compléter une playlist avant de la supprimer ne sert à
  /// rien, même si la modification a été refusée.
  Future<void> _dropEditsOf(LibraryId id) async {
    for (final change in await _outbox.watch().first) {
      if (playlistEditOf(change)?.id == id) await _outbox.remove(change.id);
    }
  }

  Future<void> _apply(PlaylistEdit edit) => _applyAll(edit.id, [edit]);

  /// Applique [edits], tous de la playlist [id], en une seule écriture.
  Future<void> _applyAll(LibraryId id, List<PlaylistEdit> edits) async {
    if (edits.isEmpty) return;
    final library = await _kept.library.watch().first;
    if (library != null) await _kept.library.keep(library.edited(edits));
    final open = await _kept.playlists.watch(id).first;
    if (open == null) return;
    final edited = open.edited(edits);
    await (edited == null
        ? _kept.playlists.forget(id)
        : _kept.playlists.keep(edited));
  }
}

/// Modification de playlist relue dans la file, revalidée comme toute entrée
/// externe ; `null` si elle est illisible ou d'un autre genre.
PlaylistEdit? playlistEditOf(PendingChange change) {
  final [playlist, ...] = change.target.split('/');
  final id = libraryIdOf(LibraryItemKind.playlist, playlist);
  if (id == null) return null;
  switch (change.operation) {
    case playlistUpdateOperation:
      final draft = playlistDraftOf(change.payload);
      return draft == null ? null : PlaylistUpdate(id: id, draft: draft);
    case playlistDeletionOperation:
      final title = _titleOf(change.payload);
      return title == null ? null : PlaylistDeletion(id: id, title: title);
  }
  return playlistTrackEditOf(id, change.operation, change.payload);
}

String? _titleOf(String payload) {
  try {
    if (jsonDecode(payload) case {'title': final String title}) return title;
  } on FormatException {
    return null;
  }
  return null;
}
