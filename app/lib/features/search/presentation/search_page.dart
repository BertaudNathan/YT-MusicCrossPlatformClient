import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/presentation/search_body.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';
import 'package:ytmusic_client/features/search/presentation/search_field.dart';
import 'package:ytmusic_client/features/search/presentation/search_filter_bar.dart';

/// Recherche dans le catalogue (US-SEARCH-01) : champ, filtres, puis
/// recherches récentes ou résultats. Le nombre de résultats est annoncé au
/// lecteur d'écran.
class SearchPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(searchControllerProvider.select((s) => s.status), (_, next) {
      if (next is SearchLoaded) _announceCount(context, next.results.length);
    });
    final controller = ref.read(searchControllerProvider.notifier);
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.searchTitle)),
      body: SafeArea(
        child: Column(
          spacing: AppSizes.spaceSm,
          children: [
            SearchField(
              onSubmitted: (text) =>
                  controller.submit(text, languageCode: language),
            ),
            SearchFilterBar(
              selected: ref.watch(
                searchControllerProvider.select((s) => s.filter),
              ),
              onSelected: (filter) =>
                  controller.choose(filter, languageCode: language),
            ),
            const Expanded(child: SearchBody()),
          ],
        ),
      ),
    );
  }

  static void _announceCount(BuildContext context, int count) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.searchResultCount(count),
        Directionality.of(context),
      ),
    );
  }
}
