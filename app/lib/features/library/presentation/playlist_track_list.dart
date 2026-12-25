import 'dart:async';
import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_actions.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_track_rows.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_header.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';

/// En-tête d'une playlist et ses actions, puis ses titres dans
/// son ordre : un titre touché la lit à partir de lui ; chacun peut être lu
/// ensuite ou ajouté à la file, comme dans les résultats de recherche, et,
/// si elle est au compte, retiré ou déplacé (US-PLAYLIST-03).
class PlaylistTrackList extends ConsumerStatefulWidget {
  const new({required this.details, super.key});

  final PlaylistDetails details;

  @override
  ConsumerState<PlaylistTrackList> createState() => _PlaylistTrackListState();
}

class _PlaylistTrackListState extends ConsumerState<PlaylistTrackList> {
  /// Ordre montré dès qu'un titre est lâché, le temps que l'appareil le garde
  /// : sinon, le titre reviendrait un instant à son ancienne place.
  List<PlaylistTrack>? _moved;

  List<PlaylistTrack> get _tracks => _moved ?? widget.details.tracks;

  @override
  void didUpdateWidget(PlaylistTrackList old) {
    super.didUpdateWidget(old);
    if (!identical(old.details, widget.details)) _moved = null;
  }

  @override
  Widget build(BuildContext context) {
    final playable = [
      for (final track in _tracks)
        if (trackResultOf(track) case final result?) (track, result),
    ];
    final results = [for (final (_, result) in playable) result];
    final actions = trackActionsOn(context, ref, results);
    final arrangement = PlaylistArrangement(
      tracks: [for (final (track, _) in playable) track],
      editable: watchEditable(ref, widget.details.playlist.id),
    );
    return readableWidth(
      PlaylistTrackRows(
        header: _header(results, actions, arrangement),
        arrangement: arrangement,
        onMove: (from, to) => _move(arrangement, from, to),
        itemBuilder: (context, index) => trackTileOf(
          context,
          actions,
          results[index],
          more: _menuOf(arrangement, index),
        ),
      ),
    );
  }

  Widget _header(
    List<TrackResult> results,
    TrackResultActions actions,
    PlaylistArrangement arrangement,
  ) => Column(
    children: [
      _PlaylistHeader(details: widget.details),
      PlaylistActions(
        details: widget.details,
        onPlay: results.isEmpty ? null : () => actions.play(results.first),
        onShuffle: results.isEmpty ? null : () => _shuffle(ref, results),
      ),
      if (results.isEmpty)
        StateMessage(
          icon: Icons.queue_music,
          message: context.l10n.playlistNoTracks,
        ),
      if (arrangement.editable && arrangement.hasDuplicates)
        Padding(
          padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
          child: Text(
            context.l10n.playlistDuplicatesHint,
            textAlign: TextAlign.center,
          ),
        ),
    ],
  );

  List<MenuAction> _menuOf(PlaylistArrangement arrangement, int index) {
    final l10n = context.l10n;
    final last = arrangement.tracks.length - 1;
    return [
      if (arrangement.movable && index > 0)
        MenuAction(
          label: l10n.queueMoveUp,
          icon: Icons.arrow_upward,
          onSelected: () => _move(arrangement, index, index - 1),
        ),
      if (arrangement.movable && index < last)
        MenuAction(
          label: l10n.queueMoveDown,
          icon: Icons.arrow_downward,
          onSelected: () => _move(arrangement, index, index + 1),
        ),
      if (arrangement.editable)
        MenuAction(
          label: l10n.playlistRemoveTrack,
          icon: Icons.remove_circle_outline,
          onSelected: () => unawaited(_remove(arrangement, index)),
        ),
    ];
  }

  void _move(PlaylistArrangement arrangement, int from, int to) {
    if (from == to) return;
    final track = arrangement.tracks[from];
    final (:tracks, :after) = arrangement.moved(from, to);
    setState(() => _moved = tracks);
    final playlist = widget.details.playlist;
    unawaited(moveInPlaylist(ref, playlist, track, after: after));
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.playlistTrackMoved(track.title, to + 1, tracks.length),
        Directionality.of(context),
      ),
    );
  }

  Future<void> _remove(PlaylistArrangement arrangement, int index) async {
    final message = context.l10n.playlistTrackRemoved;
    final messenger = ScaffoldMessenger.of(context);
    final track = arrangement.tracks[index];
    final playlist = widget.details.playlist;
    await removeFromPlaylist(
      ref,
      playlist,
      track,
      keep: arrangement.copiesOf(track) - 1,
    );
    // Un SnackBar est aussi annoncé aux lecteurs d'écran.
    messenger.showSnackBar(
      SnackBar(content: Text(message(track.title, playlist.title))),
    );
  }
}

/// Pochette de YouTube, ou l'image choisie sur l'appareil s'il y en a une.
class _PlaylistHeader extends ConsumerWidget {
  const new({required this.details});

  final PlaylistDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final playlist = details.playlist;
    final kept = ref.watch(playlistImagesProvider).value?[playlist.id];
    return CatalogPageHeader(
      title: playlist.title,
      artwork: playlist.artwork?.uri,
      artworkBytes: kept?.bytes,
      placeholder: Icons.queue_music,
      details: [
        Text(
          [
            l10n.libraryTrackCount(playlist.trackCount),
            visibilityLabel(playlist.visibility, l10n),
          ].join(l10n.searchDetailsSeparator),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Lit toute la playlist dans un ordre mélangé : un titre au hasard d'abord,
/// puis l'aléatoire du lecteur, qu'on peut désactiver ensuite.
void _shuffle(WidgetRef ref, List<TrackResult> results) {
  final queue = queueFrom(results, results[Random().nextInt(results.length)]);
  final player = ref.read(playerControllerProvider.notifier);
  unawaited(
    player.playAll(queue.tracks, queue.index).then((_) {
      if (ref.read(playerControllerProvider).queue?.shuffled ?? true) return;
      player.toggleShuffle();
    }),
  );
}

/// Titre de playlist, lisible comme un résultat du catalogue. L'API YouTube
/// Data ne distingue pas titre et clip : il est présenté comme un titre.
TrackResult? trackResultOf(PlaylistTrack track) =>
    CatalogId.create(CatalogKind.track, track.id.value).fold(
      (id) => TrackResult(
        id: id,
        title: track.title,
        isVideo: false,
        artists: track.artists,
        duration: track.duration,
        artwork: track.artwork,
      ),
      (_) => null,
    );
