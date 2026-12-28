import 'dart:async';

import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

import 'search_fakes.dart';

final CatalogId sampleAlbumId = idOf(CatalogKind.album, 'MPREb_K8qWMWVqXGi');
final CatalogId sampleArtistId = idOf(
  CatalogKind.artist,
  'UCRr1xG_2WIDs18a6cIiCxeA',
);
final ArtworkUrl? _art = ArtworkUrl.parse(
  'https://yt3.googleusercontent.com/a=w1080-h1080',
);

TrackResult _track(String id, String title) => TrackResult(
  id: idOf(CatalogKind.track, id),
  title: title,
  isVideo: false,
  artists: [Credit('Daft Punk', pageId: sampleArtistId.value)],
  album: Credit('Random Access Memories', pageId: sampleAlbumId.value),
  duration: const Duration(minutes: 4, seconds: 36),
  artwork: _art,
);

/// « Random Access Memories », deux titres.
final AlbumDetails sampleAlbum = AlbumDetails(
  id: sampleAlbumId,
  title: 'Random Access Memories',
  artists: [Credit('Daft Punk', pageId: sampleArtistId.value)],
  year: 2013,
  artwork: _art,
  tracks: [
    AlbumTrack(
      track: _track('IluRBvnYMoY', 'Give Life Back to Music'),
      number: 1,
    ),
    AlbumTrack(track: _track('5NV6Rdv1a3I', 'Get Lucky'), number: 8),
  ],
);

/// [count] albums nommés « Album 1 » à « Album [count] ».
List<AlbumResult> albumsNamed(int count) => [
  for (var i = 1; i <= count; i++)
    AlbumResult(
      id: idOf(CatalogKind.album, 'MPREb_album$i'),
      title: 'Album $i',
    ),
];

/// Daft Punk : un titre populaire, un album, un single.
final ArtistDetails sampleArtist = ArtistDetails(
  id: sampleArtistId,
  name: 'Daft Punk',
  description: 'French electronic music duo.',
  artwork: _art,
  topTracks: [_track('khnokW3Mw24', 'Instant Crush')],
  albums: [
    AlbumResult(
      id: sampleAlbumId,
      title: 'Random Access Memories',
      year: 2013,
      artwork: _art,
    ),
  ],
  singles: [
    AlbumResult(
      id: idOf(CatalogKind.album, 'MPREb_X1DQ1j0PPrX'),
      title: 'GLBTM',
    ),
  ],
);

/// Pages du catalogue en mémoire ; [failure] fait échouer chaque demande.
final class FakeCatalogPages implements CatalogPages {
  SearchFailure? failure;

  /// Retient la réponse tant qu'il n'est pas complété.
  Completer<void>? hold;
  final opened = <(CatalogId, String)>[];

  /// Artiste servi ; [sampleArtist] par défaut.
  ArtistDetails artistPage = sampleArtist;

  @override
  Stream<Result<AlbumDetails, SearchFailure>> album(
    CatalogId id, {
    required String languageCode,
  }) => Stream.fromFuture(_answer(id, languageCode, sampleAlbum));

  @override
  Stream<Result<ArtistDetails, SearchFailure>> artist(
    CatalogId id, {
    required String languageCode,
  }) => Stream.fromFuture(_answer(id, languageCode, artistPage));

  Future<Result<P, SearchFailure>> _answer<P extends Object>(
    CatalogId id,
    String languageCode,
    P page,
  ) async {
    opened.add((id, languageCode));
    await hold?.future;
    final failed = failure;
    return failed == null ? Success(page) : Err(failed);
  }
}
