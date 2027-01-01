import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_actions.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_badge.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/add_to_playlist.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_tile.dart';
import 'package:ytmusic_client/features/search/presentation/start_radio.dart';

// Lecture des titres d'une liste du catalogue (recherche, album, artiste).

/// Ce qu'on peut faire d'un titre ou d'un clip des résultats.
typedef TrackResultActions = ({
  ValueChanged<TrackResult> play,
  ValueChanged<TrackResult> playNext,
  ValueChanged<TrackResult> addToQueue,
  ValueChanged<TrackResult> addToPlaylist,
  ValueChanged<TrackResult> startRadio,

  /// Télécharger, annuler ou supprimer le téléchargement du titre.
  MenuAction? Function(TrackResult) download,

  /// État de son téléchargement, s'il en a un.
  Widget? Function(TrackResult) downloadBadge,
});

/// Choisir un résultat ferme le clavier tactile : il cachait la moitié de
/// la liste et le mini-lecteur qui apparaît.
TrackResultActions trackActionsOn(
  BuildContext context,
  WidgetRef ref,
  List<SearchResult> results,
) {
  void closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
  final downloads = ref.watch(downloadStatusesProvider);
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
    addToPlaylist: (chosen) {
      closeKeyboard();
      final track = _playlistTrackOf(chosen);
      if (track != null) unawaited(addToPlaylist(context, ref, track));
    },
    startRadio: (chosen) {
      closeKeyboard();
      unawaited(startRadio(context, ref, chosen.id, chosen.title));
    },
    download: (chosen) => _downloadAction(context, ref, chosen, downloads),
    downloadBadge: (chosen) => _downloadBadge(chosen, downloads),
  );
}

MenuAction? _downloadAction(
  BuildContext context,
  WidgetRef ref,
  TrackResult chosen,
  Map<DownloadId, DownloadStatus> downloads,
) => switch (downloadTrackOf(chosen)) {
  final track? => downloadActionOf(context, ref, track, downloads[track.id]),
  null => null,
};

Widget? _downloadBadge(
  TrackResult chosen,
  Map<DownloadId, DownloadStatus> downloads,
) => switch (downloadTrackOf(chosen)?.id) {
  final id? when downloads.containsKey(id) => DownloadBadge(id: id),
  _ => null,
};

/// Titre tel qu'une playlist du compte le garde ; `null` si son identifiant
/// n'est pas celui d'une vidéo YouTube.
PlaylistTrack? _playlistTrackOf(TrackResult result) =>
    LibraryId.create(LibraryItemKind.track, result.id.value).fold(
      (id) => PlaylistTrack(
        id: id,
        title: result.title,
        artists: result.artists,
        album: result.album,
        duration: result.duration,
        artwork: result.artwork,
      ),
      (_) => null,
    );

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

/// Menu d'un titre : lire ensuite, ajouter à la file ou à une playlist,
/// lancer sa radio (US-HOME-02), télécharger (US-OFFLINE-02), voir son album
/// et ses artistes, puis les actions [more] propres à la liste.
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
  MenuAction(
    label: context.l10n.trackAddToPlaylist,
    icon: Icons.playlist_add,
    onSelected: () => actions.addToPlaylist(result),
  ),
  MenuAction(
    label: context.l10n.radioStart,
    icon: Icons.radio,
    onSelected: () => actions.startRadio(result),
  ),
  ?actions.download(result),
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
  badge: actions.downloadBadge(track),
  onTap: () => actions.play(track),
  actions: trackMenuOf(
    context,
    actions,
    track,
    showAlbum: showAlbum,
    more: more,
  ),
);
