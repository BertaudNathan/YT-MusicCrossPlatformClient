import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_tile.dart';

// Lecture des titres d'une liste du catalogue (recherche, album, artiste).

/// Ce qu'on peut faire d'un titre ou d'un clip des résultats.
typedef TrackResultActions = ({
  ValueChanged<TrackResult> play,
  ValueChanged<TrackResult> playNext,
  ValueChanged<TrackResult> addToQueue,
});

/// Choisir un résultat ferme le clavier tactile : il cachait la moitié de
/// la liste et le mini-lecteur qui apparaît.
TrackResultActions trackActionsOn(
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

/// Menu d'un titre : lire ensuite, ajouter à la file, voir son album et
/// ses artistes, puis les actions [more] propres à la liste.
List<MenuAction> trackMenuOf(
  BuildContext context,
  TrackResultActions actions,
  TrackResult result, {
  bool showAlbum = true,
  List<MenuAction> more = const [],
}) => [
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
  ...trackPageActions(
    context,
    artists: result.artists,
    album: showAlbum ? result.album : null,
  ),
  ...more,
];

/// Titre de [actions] : le toucher lit la liste à partir de lui ; son menu
/// le place dans la file. [leading] remplace la pochette (numéro de piste) ;
/// [more] complète son menu.
SearchResultTile trackTileOf(
  BuildContext context,
  TrackResultActions actions,
  TrackResult track, {
  Widget? leading,
  bool showAlbum = true,
  List<MenuAction> more = const [],
}) => SearchResultTile(
  result: track,
  leading: leading,
  showAlbum: showAlbum,
  onTap: () => actions.play(track),
  actions: trackMenuOf(
    context,
    actions,
    track,
    showAlbum: showAlbum,
    more: more,
  ),
);
