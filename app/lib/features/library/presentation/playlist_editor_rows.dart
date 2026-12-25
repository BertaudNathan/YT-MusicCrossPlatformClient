import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/duration_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_rearrangement.dart';

/// Dit aux lecteurs d'écran la nouvelle place de [track] dans [tracks].
void announceMove(
  BuildContext context,
  List<PlaylistTrack> tracks,
  PlaylistTrack track,
) {
  final place = tracks.indexOf(track) + 1;
  unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      context.l10n.playlistTrackMoved(track.title, place, tracks.length),
      Directionality.of(context),
    ),
  );
}

/// Titres d'une playlist en cours d'édition, sous [header] : chacun se
/// choisit, se glisse par sa poignée et se retire. Au clavier, Ctrl et une
/// flèche étendent la sélection, Alt et une flèche déplacent.
class PlaylistEditorRows extends StatelessWidget {
  const new({
    required this.header,
    required this.draft,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final Widget header;
  final PlaylistRearrangement draft;
  final ValueChanged<PlaylistRearrangement> onChanged;

  /// Demande à retirer la ligne à cette place.
  final ValueChanged<int> onRemove;

  /// Clé de chaque ligne, unique même entre des copies dont la ligne n'est
  /// pas encore connue.
  List<Key> get _keys {
    final seen = <PlaylistRow, int>{};
    return [
      for (final PlaylistTrack(:row) in draft.tracks)
        ValueKey((row, seen.update(row, (n) => n + 1, ifAbsent: () => 0))),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final keys = _keys;
    return ReorderableListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      header: header,
      buildDefaultDragHandles: false,
      itemCount: draft.tracks.length,
      onReorderItem: (from, to) =>
          _move(context, draft.tracks[from], draft.moved(from, to)),
      itemBuilder: (context, index) => CallbackShortcuts(
        key: keys[index],
        bindings: _shortcuts(context, index),
        child: _EditorRow(
          index: index,
          track: draft.tracks[index],
          selected: draft.selected.contains(draft.tracks[index].row),
          onToggle: () => onChanged(draft.toggled(draft.tracks[index].row)),
          onRemove: () => onRemove(index),
        ),
      ),
    );
  }

  Map<ShortcutActivator, VoidCallback> _shortcuts(
    BuildContext context,
    int index,
  ) => {
    for (final (key, step) in const [
      (LogicalKeyboardKey.arrowUp, -1),
      (LogicalKeyboardKey.arrowDown, 1),
    ]) ...{
      SingleActivator(key, control: true): () => _extend(index, step),
      // Ctrl et une flèche sont pris par macOS.
      SingleActivator(key, meta: true): () => _extend(index, step),
      SingleActivator(key, alt: true): () =>
          _move(context, draft.tracks[index], draft.shifted(index, step)),
    },
  };

  /// Choisit cette ligne et sa voisine, qui prend le focus.
  void _extend(int index, int step) {
    final next = index + step;
    if (next < 0 || next >= draft.tracks.length) return;
    onChanged(
      draft.selecting([draft.tracks[index].row, draft.tracks[next].row]),
    );
    FocusManager.instance.primaryFocus?.focusInDirection(
      step < 0 ? TraversalDirection.up : TraversalDirection.down,
    );
  }

  void _move(
    BuildContext context,
    PlaylistTrack track,
    PlaylistRearrangement moved,
  ) {
    onChanged(moved);
    announceMove(context, moved.tracks, track);
  }
}

/// Un titre : case à cocher, pochette et titre, lus d'un seul tenant, puis la
/// corbeille et la poignée. Le toucher ou cliquer le choisit.
class _EditorRow extends StatelessWidget {
  const new({
    required this.index,
    required this.track,
    required this.selected,
    required this.onToggle,
    required this.onRemove,
  });

  final int index;
  final PlaylistTrack track;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: MergeSemantics(child: _tile(context))),
      AppIconButton(
        icon: Icons.delete_outline,
        label: context.l10n.playlistRemoveOne(track.title),
        onPressed: onRemove,
      ),
      ReorderableDragStartListener(index: index, child: const _Handle()),
    ],
  );

  Widget _tile(BuildContext context) {
    final l10n = context.l10n;
    final details = [
      if (track.artists.isNotEmpty)
        track.artists.map((artist) => artist.name).join(', '),
      if (track.duration case final duration?) durationText(duration, l10n),
    ];
    return ListTile(
      onTap: onToggle,
      contentPadding: const EdgeInsetsDirectional.only(end: AppSizes.spaceSm),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // La ligne entière prend le focus et choisit le titre.
          ExcludeFocus(
            child: Checkbox(value: selected, onChanged: (_) => onToggle()),
          ),
          ArtworkImage(uri: track.artwork?.uri, placeholder: Icons.music_note),
        ],
      ),
      title: Text(track.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: details.isEmpty
          ? null
          : Text(
              details.join(l10n.searchDetailsSeparator),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
    );
  }
}

/// Décorative pour les lecteurs d'écran et le clavier : la liste, les
/// raccourcis et le menu de la sélection déplacent aussi les titres.
class _Handle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const MouseRegion(
    cursor: SystemMouseCursors.grab,
    child: SizedBox.square(
      dimension: AppSizes.minTapTarget,
      child: ExcludeSemantics(child: Icon(Icons.drag_handle)),
    ),
  );
}
