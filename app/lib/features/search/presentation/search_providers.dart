import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/search/application/clear_recent_searches.dart';
import 'package:ytmusic_client/features/search/application/forget_recent_search.dart';
import 'package:ytmusic_client/features/search/application/remember_search.dart';
import 'package:ytmusic_client/features/search/application/search_catalog.dart';
import 'package:ytmusic_client/features/search/application/search_result_cache.dart';
import 'package:ytmusic_client/features/search/application/suggest_searches.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/kept_search_results.dart';
import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/drift_recent_searches.dart';
import 'package:ytmusic_client/features/search/infrastructure/http_catalog_search.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';

// Assemblage de la feature search ; les tests remplacent ces providers.

/// Catalogue, interrogé avec le client HTTP authentifié.
final catalogSearchProvider = Provider<CatalogSearch>(
  (ref) => HttpCatalogSearch(ref.watch(authenticatedApiClientProvider)),
);

/// Recherches récentes du compte connecté : dans la base chiffrée de son
/// espace, ou en mémoire le temps de la session sans espace (web).
final recentSearchesProvider = Provider<RecentSearches>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryRecentSearches() : DriftRecentSearches(db);
});

/// Recherches récentes, de la plus récente à la plus ancienne.
final StreamProvider<List<SearchQuery>> recentSearchListProvider =
    StreamProvider.autoDispose<List<SearchQuery>>(
      (ref) => ref.watch(recentSearchesProvider).watch(),
    );

/// Résultats gardés des recherches récentes : dans la base chiffrée de
/// l'espace du compte (retrouvés après une relance de l'app), ou en mémoire
/// sans espace (web).
final keptSearchResultsProvider = Provider<KeptSearchResults>((ref) {
  final (:db, account: _) = ref.watch(readySpaceProvider);
  return db == null ? MemoryKeptSearchResults() : DriftKeptSearchResults(db);
});

/// Résultats encore frais des recherches récentes ; les périmés sont
/// effacés dès l'ouverture.
final searchResultCacheProvider = Provider<SearchResultCache>((ref) {
  final cache = SearchResultCache(
    ref.watch(keptSearchResultsProvider),
    ref.watch(clockProvider),
  );
  unawaited(cache.forgetStale());
  return cache;
});

/// Recherche dans le catalogue.
final searchCatalogProvider = Provider<SearchCatalog>(
  (ref) => SearchCatalog(
    ref.watch(catalogSearchProvider),
    ref.watch(searchResultCacheProvider),
  ),
);

/// Suggestions de recherche : récentes d'abord, puis YouTube Music.
final suggestSearchesProvider = Provider<SuggestSearches>(
  (ref) => SuggestSearches(ref.watch(catalogSearchProvider)),
);

/// Ajout d'une recherche validée aux recherches récentes.
final rememberSearchProvider = Provider<RememberSearch>(
  (ref) => RememberSearch(ref.watch(recentSearchesProvider)),
);

/// Attente après la dernière frappe avant de chercher : une requête par
/// pause, pas par lettre.
final searchDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 100),
);

/// Effacement d'une recherche récente.
final forgetRecentSearchProvider = Provider<ForgetRecentSearch>(
  (ref) => ForgetRecentSearch(
    ref.watch(recentSearchesProvider),
    ref.watch(searchResultCacheProvider),
  ),
);

/// Effacement de toutes les recherches récentes.
final clearRecentSearchesProvider = Provider<ClearRecentSearches>(
  (ref) => ClearRecentSearches(
    ref.watch(recentSearchesProvider),
    ref.watch(searchResultCacheProvider),
  ),
);
