import 'dart:convert';

import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

/// Corps `PlaylistDraft` du contrat : la playlist sans son image, envoyée à
/// part.
Map<String, Object?> playlistDraftBody(PlaylistDraft draft) => {
  'title': draft.title.value,
  'description': draft.description.value,
  'visibility': draft.visibility.name,
};

/// Détail d'une playlist créée ou modifiée dans la file d'envoi, image
/// comprise.
String playlistDraftPayload(PlaylistDraft draft) => jsonEncode({
  ...playlistDraftBody(draft),
  if (draft.image case final image?)
    'image': {'mimeType': image.mimeType, 'bytes': base64Encode(image.bytes)},
});

/// Playlist relue dans la file, revalidée comme toute entrée externe ;
/// `null` si elle est illisible ou invalide.
PlaylistDraft? playlistDraftOf(String payload) {
  final Object? decoded;
  try {
    decoded = jsonDecode(payload);
  } on FormatException {
    return null;
  }
  if (decoded case {
    'title': final String title,
    'description': final String description,
    'visibility': final String visibility,
  }) {
    return _draftOf(title, description, visibility, decoded['image']);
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
