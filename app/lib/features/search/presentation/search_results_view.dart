import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_routes.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_tile.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Nombre de résultats, dit autrement pour ceux trouvés sur l'appareil.
String resultCountOf(int count, AppLocalizations l10n, bool local) =>
    local ? l10n.searchLocalResultCount(count) : l10n.searchResultCount(count);

/// Résultats d'une recherche, précédés de leur nombre (titre de la liste,
/// annoncé par la page au lecteur d'écran). Trouvés sur l'appareil
/// (US-SEARCH-03), ils sont précédés d'une mention, et une playlist ouvre
/// sa page de la bibliothèque.
class SearchResultsView extends StatelessWidget {
  const new({
    required this.results,
    required this.actions,
    this.local = false,
    super.key,
  });

  final List<SearchResult> results;
  final TrackResultActions actions;

  /// Trouvés sur l'appareil, le catalogue étant hors d'atteinte.
  final bool local;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (results.isEmpty) {
      return StateMessage(
        icon: local ? Icons.cloud_off : Icons.search_off,
        message: resultCountOf(0, l10n, local),
        detail: local ? l10n.searchLocalNoResultHint : l10n.searchNoResultHint,
      );
    }
    return ListView.builder(
      // Parcourir les résultats ferme le clavier tactile, qui les cachait.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: results.length + 1,
      itemBuilder: (context, index) => index == 0
          ? _ResultCount(count: results.length, local: local)
          : _tileOf(context, results[index - 1]),
    );
  }

  SearchResultTile _tileOf(BuildContext context, SearchResult result) =>
      switch (result) {
        TrackResult() => trackTileOf(context, actions, result),
        PlaylistResult(:final id) when local => SearchResultTile(
          result: result,
          onTap: () => openPlaylistPage(context, id.value),
        ),
        _ => SearchResultTile(result: result, onTap: openerOf(context, result)),
      };
}

class _ResultCount extends StatelessWidget {
  const new({required this.count, required this.local});

  final int count;
  final bool local;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.spaceXs,
        children: [
          AppHeading(
            child: Text(
              resultCountOf(count, context.l10n, local),
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (local)
            Text(
              context.l10n.searchLocalNotice,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
