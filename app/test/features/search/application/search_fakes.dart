import 'dart:async';

import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

SearchQuery queryOf(String raw) =>
    SearchQuery.create(raw).fold((q) => q, (f) => throw StateError(f.code));

CatalogId idOf(CatalogKind kind, String raw) => CatalogId.create(
  kind,
  raw,
).fold((id) => id, (f) => throw StateError(f.code));

/// Résultats fictifs d'une recherche « daft punk ».
final sampleResults = <SearchResult>[
  ArtistResult(
    id: idOf(CatalogKind.artist, 'UCRr1xG_2WIDs18a6cIiCxeA'),
    title: 'Daft Punk',
  ),
  TrackResult(
    id: idOf(CatalogKind.track, 'khnokW3Mw24'),
    title: 'Instant Crush',
    isVideo: false,
    artists: const [
      Credit('Daft Punk', pageId: 'UCRr1xG_2WIDs18a6cIiCxeA'),
      Credit('Julian Casablancas'),
    ],
    album: const Credit('Random Access Memories', pageId: 'MPREb_K8qWMWVqXGi'),
    duration: const Duration(minutes: 5, seconds: 38),
  ),
  TrackResult(
    id: idOf(CatalogKind.track, '4whD6uAryMs'),
    title: 'Digital Love',
    isVideo: true,
    explicit: true,
  ),
  AlbumResult(
    id: idOf(CatalogKind.album, 'MPREb_K8qWMWVqXGi'),
    title: 'Random Access Memories',
    artists: const ['Daft Punk'],
    year: 2013,
  ),
  PlaylistResult(
    id: idOf(CatalogKind.playlist, 'PLGfGJFH5ltY8'),
    title: 'Best of Daft Punk',
    author: 'Léa',
  ),
];

/// Catalogue factice : répond [outcome] et note chaque recherche.
final class FakeCatalogSearch implements CatalogSearch {
  new([this.outcome]);

  Result<List<SearchResult>, SearchFailure>? outcome;

  /// Retient les réponses tant qu'il n'est pas terminé.
  Completer<void>? hold;
  final searches = <(String, SearchFilter, String)>[];

  @override
  Future<Result<List<SearchResult>, SearchFailure>> search(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
  }) async {
    searches.add((query.text, filter, languageCode));
    await hold?.future;
    return outcome ?? Success(sampleResults);
  }

  /// Réponse aux suggestions ; par défaut « daft punk » et
  /// « daft punk get lucky ».
  Result<List<SearchQuery>, SearchFailure>? suggestions;
  final suggested = <(String, String)>[];

  @override
  Future<Result<List<SearchQuery>, SearchFailure>> suggest(
    SearchQuery text, {
    required String languageCode,
  }) async {
    suggested.add((text.text, languageCode));
    return suggestions ??
        Success([queryOf('daft punk'), queryOf('daft punk get lucky')]);
  }
}
