import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide SearchController;
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/presentation/search_body.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';
import 'package:ytmusic_client/features/search/presentation/search_field.dart';
import 'package:ytmusic_client/features/search/presentation/search_filter_bar.dart';
import 'package:ytmusic_client/features/search/presentation/search_results_view.dart';
import 'package:ytmusic_client/features/search/presentation/search_suggestion_bar.dart';
import 'package:ytmusic_client/features/search/presentation/search_suggestions_controller.dart';

/// Recherche dans le catalogue (US-SEARCH-01 et 02) : résultats et
/// suggestions au fil de la frappe, filtres, recherches récentes. Le nombre
/// de résultats est annoncé au lecteur d'écran.
class SearchPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  SearchController get _search => ref.read(searchControllerProvider.notifier);

  SearchSuggestionsController get _suggestions =>
      ref.read(searchSuggestionsProvider.notifier);

  String get _language => Localizations.localeOf(context).languageCode;

  @override
  Widget build(BuildContext context) {
    ref.listen(
      searchControllerProvider.select((s) => s.status),
      _announceCount,
    );
    return Scaffold(
      appBar: AppBar(title: PageHeading(context.l10n.searchTitle)),
      body: SafeArea(
        child: Column(
          spacing: AppSizes.spaceSm,
          children: [
            SearchField(
              controller: _text,
              onChanged: _type,
              onSubmitted: _submit,
            ),
            SearchSuggestionBar(
              suggestions: ref.watch(searchSuggestionsProvider),
              onPick: _pickRecent,
            ),
            SearchFilterBar(
              selected: ref.watch(
                searchControllerProvider.select((s) => s.filter),
              ),
              onSelected: _choose,
            ),
            Expanded(child: SearchBody(onPickRecent: _pickRecent)),
          ],
        ),
      ),
    );
  }

  /// Résultats et suggestions suivent la frappe.
  void _type(String text) {
    _search.type(text, languageCode: _language);
    _suggestions.type(text, languageCode: _language);
  }

  void _choose(SearchFilter filter) =>
      unawaited(_search.choose(filter, languageCode: _language));

  void _submit(String text) {
    _suggestions.clear();
    unawaited(_search.submit(text, languageCode: _language));
  }

  /// Une recherche récente ou suggérée remplit le champ et est lancée.
  void _pickRecent(SearchQuery query) {
    _text.text = query.text;
    _submit(query.text);
  }

  /// Annonce le nombre de résultats reçus.
  void _announceCount(SearchStatus? _, SearchStatus next) {
    if (next is! SearchLoaded) return;
    _announce(resultCountOf(next.results.length, context.l10n, next.local));
  }

  void _announce(String message) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ),
    );
  }
}
