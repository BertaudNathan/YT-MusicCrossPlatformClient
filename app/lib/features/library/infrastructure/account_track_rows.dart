import 'dart:convert';

import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

// Champs communs d'un titre du compte (aimé ou d'une playlist) et d'une
// playlist, au format du contrat d'API ou de la base locale, revalidés à
// chaque lecture : une valeur invalide est ignorée.

/// Champs d'un titre du compte.
typedef AccountTrackFields = ({
  LibraryId id,
  String title,
  List<Credit> artists,
  Duration? duration,
  ArtworkUrl? artwork,
});

/// Titre lu dans un corps du contrat (`LikedTrack`, `PlaylistTrack`).
AccountTrackFields? accountTrackFrom(Object? raw) {
  if (raw case {'videoId': final String rawId, 'title': final String title}
      when title.isNotEmpty) {
    final id = libraryIdOf(LibraryItemKind.track, rawId);
    if (id == null) return null;
    return (
      id: id,
      title: title,
      artists: [
        if (raw['artists'] case final List<Object?> credits)
          for (final credit in credits)
            if (credit case {'name': final String name} when name.isNotEmpty)
              Credit(name),
      ],
      duration: durationOf(raw['durationSeconds']),
      artwork: artworkOf(raw['artwork']),
    );
  }
  return null;
}

/// Titre au format du contrat, relu par [accountTrackFrom].
Map<String, Object?> accountTrackJson(AccountTrackFields track) => {
  'videoId': track.id.value,
  'title': track.title,
  'artists': [
    for (final artist in track.artists) {'name': artist.name},
  ],
  'durationSeconds': track.duration?.inSeconds,
  'artwork': track.artwork?.uri.toString(),
};

/// Playlist lue dans un corps du contrat (`LibraryPlaylist`, `PlaylistPage`).
LibraryPlaylist? libraryPlaylistFrom(Object? raw) {
  if (raw
      case {
        'playlistId': final String rawId,
        'title': final String title,
        'trackCount': final int trackCount,
        'visibility': final String rawVisibility,
      }
      when title.isNotEmpty) {
    return libraryPlaylistOf(
      rawId: rawId,
      title: title,
      trackCount: trackCount,
      visibility: rawVisibility,
      artwork: raw['artwork'],
    );
  }
  return null;
}

/// Playlist relue depuis ses champs bruts ; `null` si l'un est invalide.
LibraryPlaylist? libraryPlaylistOf({
  required String rawId,
  required String title,
  required int trackCount,
  required String visibility,
  required Object? artwork,
}) {
  final id = libraryIdOf(LibraryItemKind.playlist, rawId);
  final known = PlaylistVisibility.values.asNameMap()[visibility];
  if (id == null || known == null || trackCount < 0) return null;
  return LibraryPlaylist(
    id: id,
    title: title,
    trackCount: trackCount,
    visibility: known,
    artwork: artworkOf(artwork),
  );
}

/// Identifiant validé, ou `null`.
LibraryId? libraryIdOf(LibraryItemKind kind, String raw) =>
    LibraryId.create(kind, raw).fold((id) => id, (_) => null);

/// Ligne de playlist validée, ou `null`.
LibraryId? playlistRowIdOf(Object? raw) =>
    raw is String ? libraryIdOf(LibraryItemKind.playlistRow, raw) : null;

/// Durée positive en secondes, ou `null`.
Duration? durationOf(Object? seconds) => switch (seconds) {
  final int value when value >= 0 => Duration(seconds: value),
  _ => null,
};

/// Pochette servie par Google, ou `null`.
ArtworkUrl? artworkOf(Object? url) => switch (url) {
  final String value => ArtworkUrl.parse(value),
  _ => null,
};

/// Artistes crédités, en JSON pour la base locale.
String creditsJson(List<Credit> artists) => jsonEncode([
  for (final artist in artists) {'name': artist.name, 'pageId': artist.pageId},
]);

/// Artistes crédités relus depuis la base locale.
List<Credit> creditsOf(String raw) {
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException {
    return const [];
  }
  return [
    if (decoded is List<Object?>)
      for (final credit in decoded)
        if (credit case {'name': final String name} when name.isNotEmpty)
          Credit(
            name,
            pageId: switch (credit['pageId']) {
              final String id => id,
              _ => null,
            },
          ),
  ];
}
