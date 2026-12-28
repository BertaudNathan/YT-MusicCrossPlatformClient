import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/duration_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_rearrangement.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_drag_group.dart';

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
class PlaylistEditorRows extends StatefulWidget {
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

  @override
  State<PlaylistEditorRows> createState() => _PlaylistEditorRowsState();
}

class _PlaylistEditorRowsState extends State<PlaylistEditorRows> {
  PlaylistRearrangement get _draft => widget.draft;

  /// Place de la ligne tenue. Le reste de sa sélection la suit : replié dans
  /// la liste, il est dessiné avec elle.
  int? _held;

  /// Vrai une fois la ligne tenue lâchée, et non son glissement interrompu.
  bool _dropped = false;

  /// Chemin parcouru depuis qu'elle est tenue : la toucher sans la tirer ne
  /// doit rien déplacer.
  double _travelled = 0;

  /// Clé de chaque ligne, unique même entre des copies dont la ligne n'est
  /// pas encore connue.
  List<Key> get _keys {
    final seen = <PlaylistRow, int>{};
    return [
      for (final PlaylistTrack(:row) in _draft.tracks)
        ValueKey((row, seen.update(row, (n) => n + 1, ifAbsent: () => 0))),
    ];
  }

  bool _isSelected(int index) =>
      _draft.selected.contains(_draft.tracks[index].row);

  /// Vrai si la ligne suit celle tenue.
  bool _follows(int index) {
    final held = _held;
    return held != null &&
        index != held &&
        _isSelected(held) &&
        _isSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final keys = _keys;
    return Listener(
      onPointerMove: (event) => _travelled += event.delta.distance,
      child: ReorderableListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        header: widget.header,
        buildDefaultDragHandles: false,
        itemCount: _draft.tracks.length,
        onReorderStart: _hold,
        onReorderEnd: (_) => _dropped = true,
        onReorderItem: _drop,
        proxyDecorator: (child, index, _) => _groupOf(child, index),
        itemBuilder: (context, index) => CallbackShortcuts(
          key: keys[index],
          bindings: _shortcuts(index),
          child: _follows(index) ? const SizedBox.shrink() : _row(index),
        ),
      ),
    );
  }

  Widget _row(int index) => _EditorRow(
    index: index,
    track: _draft.tracks[index],
    selected: _isSelected(index),
    onToggle: () => widget.onChanged(_draft.toggled(_draft.tracks[index].row)),
    onRemove: () => widget.onRemove(index),
  );

  Widget _groupOf(Widget held, int index) {
    final others = [
      for (var other = 0; other < _draft.tracks.length; other++)
        if (_follows(other)) other,
    ];
    return PlaylistDragGroup(
      held: held,
      above: [...others.where((other) => other < index)],
      below: [...others.where((other) => other > index)],
      rowBuilder: _row,
      onRemoved: _release,
    );
  }

  void _hold(int index) => setState(() {
    _held = index;
    _dropped = false;
    _travelled = 0;
  });

  void _drop(int from, int to) {
    setState(() => _held = null);
    _move(_draft.tracks[from], _draft.moved(from, to));
  }

  /// La liste ne dit rien d'une ligne lâchée à sa place. Sa sélection, montrée
  /// rassemblée autour d'elle, le reste si elle a été tirée.
  void _release() {
    final held = _held;
    if (!mounted || held == null) return;
    setState(() => _held = null);
    if (!_dropped || _travelled < kTouchSlop) return;
    final gathered = _draft.moved(held, held);
    if (!listEquals(gathered.tracks, _draft.tracks)) {
      _move(_draft.tracks[held], gathered);
    }
  }

  Map<ShortcutActivator, VoidCallback> _shortcuts(int index) => {
    for (final (key, step) in const [
      (LogicalKeyboardKey.arrowUp, -1),
      (LogicalKeyboardKey.arrowDown, 1),
    ]) ...{
      SingleActivator(key, control: true): () => _extend(index, step),
      // Ctrl et une flèche sont pris par macOS.
      SingleActivator(key, meta: true): () => _extend(index, step),
      SingleActivator(key, alt: true): () =>
          _move(_draft.tracks[index], _draft.shifted(index, step)),
    },
  };

  /// Choisit cette ligne et sa voisine, qui prend le focus.
  void _extend(int index, int step) {
    final next = index + step;
    if (next < 0 || next >= _draft.tracks.length) return;
    widget.onChanged(
      _draft.selecting([_draft.tracks[index].row, _draft.tracks[next].row]),
    );
    FocusManager.instance.primaryFocus?.focusInDirection(
      step < 0 ? TraversalDirection.up : TraversalDirection.down,
    );
  }

  void _move(PlaylistTrack track, PlaylistRearrangement moved) {
    widget.onChanged(moved);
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
        variant: AppButtonVariant.dangerText,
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
