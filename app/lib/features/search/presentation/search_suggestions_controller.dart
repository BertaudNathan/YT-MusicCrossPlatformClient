import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_suggestion.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';

/// Suggestions montrées sous le champ, liées à la page : la quitter les
/// oublie.
final NotifierProvider<SearchSuggestionsController, List<SearchSuggestion>>
searchSuggestionsProvider =
    NotifierProvider.autoDispose<
      SearchSuggestionsController,
      List<SearchSuggestion>
    >(SearchSuggestionsController.new);

/// Suggère des recherches pendant la saisie (US-SEARCH-02), après la même
/// pause que la recherche : une demande par pause, pas par lettre.
class SearchSuggestionsController extends Notifier<List<SearchSuggestion>> {
  // Chaque demande a son numéro : seule la plus récente s'affiche.
  int _request = 0;
  Timer? _typing;

  // Recherches récentes déjà lues : rien à relire à chaque frappe.
  List<SearchQuery> _recent = const [];

  @override
  List<SearchSuggestion> build() {
    ref
      ..onDispose(() => _typing?.cancel())
      ..listen(
        recentSearchListProvider,
        (_, next) => _recent = next.value ?? _recent,
        fireImmediately: true,
      );
    return const [];
  }

  /// Suggère pour [raw] après une pause ; un texte vide n'en a aucune.
  void type(String raw, {required String languageCode}) {
    _typing?.cancel();
    final request = ++_request;
    final text = SearchQuery.create(raw).fold((q) => q, (_) => null);
    if (text == null) {
      state = const [];
      return;
    }
    _typing = Timer(ref.read(searchDebounceProvider), () async {
      final suggestions = await ref.read(suggestSearchesProvider)(
        text,
        recent: _recent,
        languageCode: languageCode,
      );
      if (ref.mounted && request == _request) state = suggestions;
    });
  }

  /// Oublie les suggestions : une recherche vient d'être choisie.
  void clear() {
    _typing?.cancel();
    _request++;
    state = const [];
  }
}
