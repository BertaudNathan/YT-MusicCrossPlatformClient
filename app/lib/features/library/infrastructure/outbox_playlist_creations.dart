import 'dart:convert';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/change_ids.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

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
    payload: _payloadOf(draft),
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

  static String _payloadOf(PlaylistDraft draft) => jsonEncode({
    'title': draft.title.value,
    'description': draft.description.value,
    'visibility': draft.visibility.name,
    if (draft.image case final image?)
      'image': {'mimeType': image.mimeType, 'bytes': base64Encode(image.bytes)},
  });
}

/// Création relue dans une modification de la file, revalidée comme toute
/// entrée externe ; `null` si elle est illisible ou invalide.
PendingPlaylist? pendingPlaylistOf(PendingChange change) {
  final Object? decoded;
  try {
    decoded = jsonDecode(change.payload);
  } on FormatException {
    return null;
  }
  if (decoded case {
    'title': final String title,
    'description': final String description,
    'visibility': final String visibility,
  }) {
    final draft = _draftOf(title, description, visibility, decoded['image']);
    return draft == null
        ? null
        : PendingPlaylist(key: change.target, draft: draft);
  }
  return null;
}

PlaylistDraft? _draftOf(
  String rawTitle,
  String rawDescription,
  String rawVisibility,
  Object? rawImage,
) {
  final title = _valueOf(PlaylistTitle.create(rawTitle));
  final description = _valueOf(PlaylistDescription.create(rawDescription));
  final visibility = PlaylistVisibility.values.asNameMap()[rawVisibility];
  final image = rawImage == null ? null : _imageOf(rawImage);
  if (title == null || description == null || visibility == null) return null;
  if (rawImage != null && image == null) return null;
  return PlaylistDraft(
    title: title,
    description: description,
    visibility: visibility,
    image: image,
  );
}

PlaylistImage? _imageOf(Object raw) {
  if (raw case {'bytes': final String bytes}) {
    try {
      return _valueOf(PlaylistImage.create(base64Decode(bytes)));
    } on FormatException {
      return null;
    }
  }
  return null;
}

T? _valueOf<T>(Result<T, Failure> result) =>
    result.fold((value) => value, (_) => null);
