import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_tile.dart';

/// Ce qu'on peut faire d'un titre ou d'un clip des résultats.
typedef TrackResultActions = ({
  ValueChanged<TrackResult> play,
  ValueChanged<TrackResult> playNext,
  ValueChanged<TrackResult> addToQueue,
});

/// Résultats d'une recherche, précédés de leur nombre (titre de la liste,
/// annoncé par la page au lecteur d'écran).
class SearchResultsView extends StatelessWidget {
  const new({required this.results, required this.actions, super.key});

  final List<SearchResult> results;
  final TrackResultActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (results.isEmpty) {
      return StateMessage(
        icon: Icons.search_off,
        message: l10n.searchResultCount(0),
        detail: l10n.searchNoResultHint,
      );
    }
    return ListView.builder(
      // Parcourir les résultats ferme le clavier tactile, qui les cachait.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: results.length + 1,
      itemBuilder: (context, index) => index == 0
          ? _ResultCount(count: results.length)
          : _tileOf(context, results[index - 1]),
    );
  }

  SearchResultTile _tileOf(BuildContext context, SearchResult result) =>
      switch (result) {
        TrackResult() => SearchResultTile(
          result: result,
          onTap: () => actions.play(result),
          actions: _menuOf(context, result),
        ),
        _ => SearchResultTile(result: result),
      };

  List<MenuAction> _menuOf(BuildContext context, TrackResult result) => [
    MenuAction(
      label: context.l10n.trackPlayNext,
      icon: Icons.playlist_play,
      onSelected: () => actions.playNext(result),
    ),
    MenuAction(
      label: context.l10n.trackAddToQueue,
      icon: Icons.queue_music,
      onSelected: () => actions.addToQueue(result),
    ),
  ];
}

class _ResultCount extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
      child: Semantics(
        header: true,
        child: Text(
          context.l10n.searchResultCount(count),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
