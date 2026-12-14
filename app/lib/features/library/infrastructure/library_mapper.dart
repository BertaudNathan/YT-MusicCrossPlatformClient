import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

// Corps de `GET /v1/library` (`Library`, docs/api/openapi.json), validé à la
// frontière : un élément invalide est ignoré, pas le reste.

/// Bibliothèque lue dans [body], synchronisée à [syncedAt], ou `null` si le
/// corps n'a pas la forme promise.
Library? libraryFrom(Object? body, {required DateTime syncedAt}) {
  if (body case {
    'playlists': final List<Object?> playlists,
    'likedTracks': final List<Object?> liked,
  }) {
    return Library(
      syncedAt: syncedAt,
      playlists: [for (final raw in playlists) ?_playlist(raw)],
      likedTracks: [for (final raw in liked) ?_liked(raw)],
    );
  }
  return null;
}

LibraryPlaylist? _playlist(Object? raw) {
  if (raw
      case {
        'playlistId': final String rawId,
        'title': final String title,
        'trackCount': final int trackCount,
        'visibility': final String rawVisibility,
      }
      when title.isNotEmpty && trackCount >= 0) {
    final id = _idOf(LibraryItemKind.playlist, rawId);
    final visibility = PlaylistVisibility.values.asNameMap()[rawVisibility];
    if (id == null || visibility == null) return null;
    return LibraryPlaylist(
      id: id,
      title: title,
      trackCount: trackCount,
      visibility: visibility,
      artwork: _artworkOf(raw),
    );
  }
  return null;
}

LikedTrack? _liked(Object? raw) {
  if (raw case {'videoId': final String rawId, 'title': final String title}
      when title.isNotEmpty) {
    final id = _idOf(LibraryItemKind.track, rawId);
    if (id == null) return null;
    return LikedTrack(
      id: id,
      title: title,
      artists: _creditsOf(raw['artists']),
      duration: switch (raw['durationSeconds']) {
        final int seconds when seconds >= 0 => Duration(seconds: seconds),
        _ => null,
      },
      artwork: _artworkOf(raw),
    );
  }
  return null;
}

LibraryId? _idOf(LibraryItemKind kind, String raw) =>
    LibraryId.create(kind, raw).fold((id) => id, (_) => null);

ArtworkUrl? _artworkOf(Map<Object?, Object?> json) => switch (json['artwork']) {
  final String url => ArtworkUrl.parse(url),
  _ => null,
};

/// Artistes crédités ; l'API YouTube Data ne donne pas leur page.
List<Credit> _creditsOf(Object? raw) => [
  if (raw is List<Object?>)
    for (final credit in raw)
      if (credit case {'name': final String name} when name.isNotEmpty)
        Credit(name),
];
