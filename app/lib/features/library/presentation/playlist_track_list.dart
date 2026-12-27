import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_rearrangement.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_actions.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_editor.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_editor_rows.dart';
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
/// si elle est au compte, retiré ou déplacé, un par un ou dans le mode
/// édition (US-PLAYLIST-03).
class PlaylistTrackList extends ConsumerStatefulWidget {
  const new({required this.details, super.key});

  final PlaylistDetails details;

  @override
  ConsumerState<PlaylistTrackList> createState() => _PlaylistTrackListState();
}

class _PlaylistTrackListState extends ConsumerState<PlaylistTrackList> {
  /// Vrai dans le mode édition des titres.
  bool _editing = false;

  /// Ordre montré dès qu'il change, le temps que l'appareil le garde : sinon,
  /// l'ancien reviendrait un instant.
  List<PlaylistTrack>? _changed;

  List<PlaylistTrack> get _tracks => _changed ?? widget.details.tracks;

  // Toujours défilable : « tirer pour actualiser » marche aussi vide.
  static const _physics = AlwaysScrollableScrollPhysics();

  @override
  void didUpdateWidget(PlaylistTrackList old) {
    super.didUpdateWidget(old);
    if (!identical(old.details, widget.details)) _changed = null;
  }

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      return PlaylistEditor(
        details: widget.details,
        header: _PlaylistHeader(details: widget.details),
        onClose: (saved) => setState(() {
          _editing = false;
          _changed = saved ?? _changed;
        }),
      );
    }
    final playable = [
      for (final (index, track) in _tracks.indexed)
        if (trackResultOf(track) case final result?) (index, result),
    ];
    final results = [for (final (_, result) in playable) result];
    final actions = trackActionsOn(context, ref, results);
    final editable = watchEditable(ref, widget.details.playlist.id);
    return readableWidth(
      ListView.builder(
        physics: _physics,
        itemCount: playable.length + 1,
        itemBuilder: (context, row) {
          if (row == 0) return _header(results, actions);
          final (index, result) = playable[row - 1];
          final more = editable ? _menuOf(index) : const <MenuAction>[];
          return trackTileOf(context, actions, result, more: more);
        },
      ),
    );
  }

  Widget _header(List<TrackResult> results, TrackResultActions actions) =>
      Column(
        children: [
          _PlaylistHeader(details: widget.details),
          PlaylistActions(
            details: widget.details,
            onPlay: results.isEmpty ? null : () => actions.play(results.first),
            onShuffle: results.isEmpty ? null : () => shuffleAll(ref, results),
            downloads: [for (final result in results) ?downloadTrackOf(result)],
            onArrange: _tracks.isEmpty
                ? null
                : () => setState(() => _editing = true),
          ),
          if (results.isEmpty)
            StateMessage(
              icon: Icons.queue_music,
              message: context.l10n.playlistNoTracks,
            ),
        ],
      );

  /// Changer un seul titre sans passer par le mode édition.
  List<MenuAction> _menuOf(int index) {
    final l10n = context.l10n;
    return [
      if (index > 0)
        MenuAction(
          label: l10n.queueMoveUp,
          icon: Icons.arrow_upward,
          onSelected: () => _shift(index, -1),
        ),
      if (index < _tracks.length - 1)
        MenuAction(
          label: l10n.queueMoveDown,
          icon: Icons.arrow_downward,
          onSelected: () => _shift(index, 1),
        ),
      MenuAction(
        label: l10n.playlistRemoveTrack,
        icon: Icons.remove_circle_outline,
        onSelected: () => unawaited(_remove(index)),
      ),
    ];
  }

  PlaylistRearrangement get _draft =>
      PlaylistRearrangement.of(widget.details.withTracks(_tracks));

  void _shift(int index, int step) {
    final track = _tracks[index];
    final draft = _draft.shifted(index, step);
    // Entre deux voisins, `edits` pourrait déplacer l'autre.
    unawaited(arrangePlaylist(ref, [draft.moveOf(track)]));
    setState(() => _changed = draft.tracks);
    announceMove(context, draft.tracks, track);
  }

  Future<void> _remove(int index) async {
    final message = context.l10n.playlistTrackRemoved;
    final messenger = ScaffoldMessenger.of(context);
    final track = _tracks[index];
    final draft = _draft.withoutAt(index);
    final saved = arrangePlaylist(ref, draft.edits);
    setState(() => _changed = draft.tracks);
    await saved;
    // Un SnackBar est aussi annoncé aux lecteurs d'écran.
    messenger.showSnackBar(
      SnackBar(
        content: Text(message(track.title, widget.details.playlist.title)),
      ),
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
void shuffleAll(WidgetRef ref, List<TrackResult> results) {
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
        album: track.album,
        duration: track.duration,
        artwork: track.artwork,
      ),
      (_) => null,
    );
