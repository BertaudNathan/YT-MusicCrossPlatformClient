import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';

/// Avancement de la recherche affichée.
@immutable
sealed class SearchStatus {
  const new();
}

/// Aucune recherche lancée : les recherches récentes s'affichent.
final class SearchIdle extends SearchStatus {
  const new();
}

/// Recherche en cours.
final class SearchLoading extends SearchStatus {
  const new();
}

/// Résultats reçus, peut-être aucun.
final class SearchLoaded extends SearchStatus {
  const new(this.results);

  final List<SearchResult> results;
}

/// Recherche échouée ; elle peut être relancée.
final class SearchFailed extends SearchStatus {
  const new(this.failure);

  final SearchFailure failure;
}

/// État de la page de recherche.
@immutable
final class SearchState {
  const new({
    this.filter = SearchFilter.all,
    this.query,
    this.status = const SearchIdle(),
  });

  final SearchFilter filter;

  /// Dernière recherche lancée.
  final SearchQuery? query;
  final SearchStatus status;
}

/// Recherche affichée, liée à la page : la quitter l'oublie.
final NotifierProvider<SearchController, SearchState> searchControllerProvider =
    NotifierProvider.autoDispose<SearchController, SearchState>(
      SearchController.new,
    );

/// Lance les recherches et gère les recherches récentes (US-SEARCH-01).
class SearchController extends Notifier<SearchState> {
  // Chaque recherche a son numéro : seule la plus récente s'affiche.
  int _request = 0;

  @override
  SearchState build() => const SearchState();

  /// Cherche [raw] ; un texte vide ou invalide est ignoré.
  Future<void> submit(String raw, {required String languageCode}) async {
    final query = SearchQuery.create(raw).fold((q) => q, (_) => null);
    if (query == null) return;
    await _run(query, state.filter, languageCode);
  }

  /// Change le genre de résultats et relance la recherche en cours.
  Future<void> choose(
    SearchFilter filter, {
    required String languageCode,
  }) async {
    final query = state.query;
    if (query == null) {
      state = SearchState(filter: filter);
      return;
    }
    await _run(query, filter, languageCode);
  }

  /// Relance la dernière recherche.
  Future<void> retry({required String languageCode}) async {
    final query = state.query;
    if (query != null) await _run(query, state.filter, languageCode);
  }

  /// Efface une recherche récente.
  Future<void> forget(SearchQuery query) =>
      ref.read(forgetRecentSearchProvider)(query);

  /// Efface toutes les recherches récentes.
  Future<void> clearRecent() => ref.read(clearRecentSearchesProvider)();

  Future<void> _run(
    SearchQuery query,
    SearchFilter filter,
    String languageCode,
  ) async {
    final request = ++_request;
    state = SearchState(
      filter: filter,
      query: query,
      status: const SearchLoading(),
    );
    final outcome = await ref.read(searchCatalogProvider)(
      query,
      filter,
      languageCode: languageCode,
    );
    if (!ref.mounted || request != _request) return;
    state = SearchState(
      filter: filter,
      query: query,
      status: outcome.fold(SearchLoaded.new, SearchFailed.new),
    );
  }
}
