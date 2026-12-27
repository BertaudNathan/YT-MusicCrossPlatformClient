import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';
import 'package:ytmusic_client/features/search/presentation/local_search_content.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';

import '../application/search_fakes.dart';

/// Catalogue qui ne répond qu'à la demande, pour croiser deux recherches ;
/// sans suggestion.
final class SlowCatalog implements CatalogSearch {
  final pending = <Completer<Result<List<SearchResult>, SearchFailure>>>[];

  @override
  Future<Result<List<SearchResult>, SearchFailure>> search(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
  }) {
    final answer = Completer<Result<List<SearchResult>, SearchFailure>>();
    pending.add(answer);
    return answer.future;
  }

  @override
  Future<Result<List<SearchQuery>, SearchFailure>> suggest(
    SearchQuery text, {
    required String languageCode,
  }) async => const Success([]);
}

/// Contrôleur de recherche branché sur des doubles.
final class SearchHarness {
  new({CatalogSearch? catalog, this.local = const []})
    : catalog = catalog ?? FakeCatalogSearch() {
    container = ProviderContainer(
      overrides: [
        catalogSearchProvider.overrideWithValue(this.catalog),
        recentSearchesProvider.overrideWithValue(recent),
        keptSearchResultsProvider.overrideWithValue(kept),
        searchDebounceProvider.overrideWithValue(Duration.zero),
        localSearchContentProvider.overrideWithValue(local),
        connectivityStatusProvider.overrideWith((ref) => network.stream),
      ],
    );
    addTearDown(container.dispose);
    container.listen(searchControllerProvider, (_, _) {});
  }

  final CatalogSearch catalog;

  /// Contenu gardé sur l'appareil, cherché hors connexion.
  List<SearchResult> local;

  /// Change le contenu gardé, comme un téléchargement qui finit.
  void keepLocally(List<SearchResult> content) {
    local = content;
    container.updateOverrides([
      catalogSearchProvider.overrideWithValue(catalog),
      recentSearchesProvider.overrideWithValue(recent),
      keptSearchResultsProvider.overrideWithValue(kept),
      searchDebounceProvider.overrideWithValue(Duration.zero),
      localSearchContentProvider.overrideWithValue(content),
      connectivityStatusProvider.overrideWith((ref) => network.stream),
    ]);
  }

  final recent = MemoryRecentSearches();
  final kept = MemoryKeptSearchResults();

  /// Accès au serveur annoncé par la sonde.
  final network = StreamController<ConnectivityStatus>.broadcast();
  late final ProviderContainer container;

  SearchController get controller =>
      container.read(searchControllerProvider.notifier);

  SearchState get state => container.read(searchControllerProvider);
}
