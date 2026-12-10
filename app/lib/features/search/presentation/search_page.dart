import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide SearchController;
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/presentation/search_body.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';
import 'package:ytmusic_client/features/search/presentation/search_field.dart';
import 'package:ytmusic_client/features/search/presentation/search_filter_bar.dart';

/// Recherche dans le catalogue (US-SEARCH-01) : résultats au fil de la
/// frappe, filtres, recherches récentes. Le nombre de résultats est annoncé
/// au lecteur d'écran.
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

  String get _language => Localizations.localeOf(context).languageCode;

  @override
  Widget build(BuildContext context) {
    ref.listen(searchControllerProvider.select((s) => s.status), (_, next) {
      if (next is SearchLoaded) _announceCount(next.results.length);
    });
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.searchTitle)),
      body: SafeArea(
        child: Column(
          spacing: AppSizes.spaceSm,
          children: [
            SearchField(
              controller: _text,
              onChanged: (text) => _search.type(text, languageCode: _language),
              onSubmitted: (text) =>
                  unawaited(_search.submit(text, languageCode: _language)),
            ),
            SearchFilterBar(
              selected: ref.watch(
                searchControllerProvider.select((s) => s.filter),
              ),
              onSelected: (filter) =>
                  unawaited(_search.choose(filter, languageCode: _language)),
            ),
            Expanded(child: SearchBody(onPickRecent: _pickRecent)),
          ],
        ),
      ),
    );
  }

  /// Une recherche récente remplit le champ et est relancée.
  void _pickRecent(SearchQuery query) {
    _text.text = query.text;
    unawaited(_search.submit(query.text, languageCode: _language));
  }

  void _announceCount(int count) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.searchResultCount(count),
        Directionality.of(context),
      ),
    );
  }
}
