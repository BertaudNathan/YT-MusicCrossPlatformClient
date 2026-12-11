import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';
import 'package:ytmusic_client/features/search/presentation/recent_search_list.dart';
import 'package:ytmusic_client/features/search/presentation/search_controller.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';
import 'package:ytmusic_client/features/search/presentation/search_results_view.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Contenu sous les filtres, selon l'avancement de la recherche.
class SearchBody extends ConsumerWidget {
  const new({required this.onPickRecent, super.key});

  /// Recherche récente choisie, relancée par la page.
  final ValueChanged<SearchQuery> onPickRecent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(searchControllerProvider.notifier);
    final language = Localizations.localeOf(context).languageCode;
    return switch (ref.watch(searchControllerProvider).status) {
      SearchIdle() => RecentSearchList(
        searches: ref.watch(recentSearchListProvider).value ?? const [],
        onSearch: onPickRecent,
        onForget: controller.forget,
        onClear: controller.clearRecent,
      ),
      SearchLoading(:final previous?) => _Refreshing(
        results: previous,
        actions: _actionsOn(context, ref, previous),
      ),
      SearchLoading() => const _Loading(),
      SearchLoaded(:final results) => SearchResultsView(
        results: results,
        actions: _actionsOn(context, ref, results),
      ),
      SearchFailed(:final failure) => StateMessage(
        icon: failure == SearchFailure.offline
            ? Icons.cloud_off
            : Icons.error_outline,
        message: failureMessage(failure, context.l10n),
        actionLabel: context.l10n.searchRetryButton,
        onAction: () => controller.retry(languageCode: language),
      ),
    };
  }
}

/// Choisir un résultat ferme le clavier tactile : il cachait la moitié de
/// la liste et le mini-lecteur qui apparaît.
TrackResultActions _actionsOn(
  BuildContext context,
  WidgetRef ref,
  List<SearchResult> results,
) {
  void closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
  return (
    play: (chosen) {
      closeKeyboard();
      _play(ref, results, chosen);
    },
    playNext: (chosen) {
      closeKeyboard();
      _enqueue(context, ref, chosen, next: true);
    },
    addToQueue: (chosen) {
      closeKeyboard();
      _enqueue(context, ref, chosen, next: false);
    },
  );
}

/// Place [chosen] dans la file (ensuite ou à la fin) et le confirme.
void _enqueue(
  BuildContext context,
  WidgetRef ref,
  TrackResult chosen, {
  required bool next,
}) {
  final track = queuedTrackOf(chosen);
  if (track == null) return;
  final player = ref.read(playerControllerProvider.notifier);
  unawaited(next ? player.playNext(track) : player.addToQueue(track));
  final l10n = context.l10n;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        next ? l10n.queueAddedNext(track.title) : l10n.queueAdded(track.title),
      ),
    ),
  );
}

/// Lit les titres et clips des résultats, à partir de celui touché.
void _play(WidgetRef ref, List<SearchResult> results, TrackResult chosen) {
  final queue = queueFrom(results, chosen);
  unawaited(
    ref
        .read(playerControllerProvider.notifier)
        .playAll(queue.tracks, queue.index),
  );
}

/// Message d'un échec de recherche.
String failureMessage(SearchFailure failure, AppLocalizations l10n) =>
    switch (failure) {
      SearchFailure.offline => l10n.searchFailureOffline,
      SearchFailure.unavailable => l10n.searchFailureUnavailable,
      SearchFailure.signedOut => l10n.searchFailureSignedOut,
      _ => l10n.searchFailureUnexpected,
    };

/// Derniers résultats reçus, gardés pendant la recherche suivante, sous une
/// barre de chargement posée par-dessus pour ne pas décaler la liste.
class _Refreshing extends StatelessWidget {
  const new({required this.results, required this.actions});

  final List<SearchResult> results;
  final TrackResultActions actions;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SearchResultsView(results: results, actions: actions),
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: LinearProgressIndicator(
            semanticsLabel: context.l10n.searchLoadingLabel,
          ),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(
      semanticsLabel: context.l10n.searchLoadingLabel,
    ),
  );
}
