import 'dart:async';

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

/// Recherche en cours ; les derniers résultats reçus restent visibles.
final class SearchLoading extends SearchStatus {
  const new({this.previous});

  /// Résultats de la dernière recherche terminée, s'il y en a.
  final List<SearchResult>? previous;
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

  // Recherche attendue après la dernière frappe.
  Timer? _typing;

  // Dernier texte valide saisi ou validé, même pas encore cherché.
  SearchQuery? _latest;

  // Dernière recherche validée : ses résultats vont au cache.
  SearchQuery? _submitted;

  @override
  SearchState build() {
    ref.onDispose(() => _typing?.cancel());
    return const SearchState();
  }

  /// Cherche pendant la saisie, après une courte pause, sans rien garder
  /// dans les recherches récentes. Un texte vide revient aux recherches
  /// récentes.
  void type(String raw, {required String languageCode}) {
    _typing?.cancel();
    final query = _latest = _queryOf(raw);
    if (query == null) {
      _request++;
      state = SearchState(filter: state.filter);
      return;
    }
    _typing = Timer(ref.read(searchDebounceProvider), () {
      unawaited(_run(query, state.filter, languageCode));
    });
  }

  /// Cherche [raw] tout de suite et le garde dans les recherches récentes ;
  /// un texte vide ou invalide est ignoré.
  Future<void> submit(String raw, {required String languageCode}) async {
    _typing?.cancel();
    final query = _queryOf(raw);
    if (query == null) return;
    _latest = _submitted = query;
    await ref.read(rememberSearchProvider)(query);
    await _run(query, state.filter, languageCode);
  }

  /// Change le genre de résultats et relance la recherche en cours.
  Future<void> choose(
    SearchFilter filter, {
    required String languageCode,
  }) async {
    _typing?.cancel();
    final query = _latest;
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

  List<SearchResult>? get _shownResults => switch (state.status) {
    SearchLoaded(:final results) => results,
    SearchLoading(:final previous) => previous,
    _ => null,
  };

  static SearchQuery? _queryOf(String raw) =>
      SearchQuery.create(raw).fold((q) => q, (_) => null);

  Future<void> _run(
    SearchQuery query,
    SearchFilter filter,
    String languageCode,
  ) async {
    final request = ++_request;
    state = SearchState(
      filter: filter,
      query: query,
      status: SearchLoading(previous: _shownResults),
    );
    final outcome = await ref.read(searchCatalogProvider)(
      query,
      filter,
      languageCode: languageCode,
      keep: _submitted?.sameAs(query) ?? false,
    );
    if (!ref.mounted || request != _request) return;
    state = SearchState(
      filter: filter,
      query: query,
      status: outcome.fold(SearchLoaded.new, SearchFailed.new),
    );
  }
}
