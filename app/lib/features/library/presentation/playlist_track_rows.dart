import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

/// Titres montrés d'une playlist, et ce qu'on peut y changer.
@immutable
final class PlaylistArrangement {
  const new({required this.tracks, required this.editable});

  final List<PlaylistTrack> tracks;

  /// Vrai si la playlist est au compte.
  final bool editable;

  bool get hasDuplicates =>
      {for (final track in tracks) track.id}.length < tracks.length;

  /// Un titre se place après un autre : présent deux fois, on ne saurait pas
  /// duquel il s'agit (ADR 0025).
  bool get movable => editable && !hasDuplicates;

  int copiesOf(PlaylistTrack track) =>
      tracks.where((other) => other.id == track.id).length;

  /// Ordre une fois le titre [from] placé en [to], et celui qu'il suit.
  ({List<PlaylistTrack> tracks, LibraryId? after}) moved(int from, int to) {
    final others = [...tracks]..removeAt(from);
    final after = to == 0 ? null : others[to - 1].id;
    return (tracks: others..insert(to, tracks[from]), after: after);
  }
}

/// Lignes d'une playlist sous [header]. Les titres déplaçables se glissent :
/// par leur poignée à la souris, après un appui long au doigt.
class PlaylistTrackRows extends StatelessWidget {
  const new({
    required this.header,
    required this.arrangement,
    required this.onMove,
    required this.itemBuilder,
    super.key,
  });

  final Widget header;
  final PlaylistArrangement arrangement;
  final void Function(int from, int to) onMove;
  final IndexedWidgetBuilder itemBuilder;

  // Toujours défilable : « tirer pour actualiser » marche aussi vide.
  static const _physics = AlwaysScrollableScrollPhysics();

  /// Le dernier doublon retiré change de liste : l'endroit où on en était est
  /// gardé.
  static const PageStorageKey<String> _place = PageStorageKey(
    'playlist-tracks',
  );

  @override
  Widget build(BuildContext context) {
    final count = arrangement.tracks.length;
    // Une liste réordonnable propose toujours de déplacer ses lignes aux
    // lecteurs d'écran : elle ne sert que si c'est possible.
    if (!arrangement.movable) {
      return ListView.builder(
        key: _place,
        physics: _physics,
        itemCount: count + 1,
        itemBuilder: (context, index) =>
            index == 0 ? header : itemBuilder(context, index - 1),
      );
    }
    return ReorderableListView.builder(
      key: _place,
      physics: _physics,
      header: header,
      buildDefaultDragHandles: false,
      itemCount: count,
      onReorderItem: onMove,
      itemBuilder: (context, index) => _DraggableRow(
        key: ValueKey(arrangement.tracks[index].id),
        index: index,
        child: itemBuilder(context, index),
      ),
    );
  }
}

class _DraggableRow extends StatelessWidget {
  const new({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.fuchsia =>
      ReorderableDelayedDragStartListener(index: index, child: child),
    TargetPlatform.windows ||
    TargetPlatform.macOS ||
    TargetPlatform.linux => Row(
      children: [
        Expanded(child: child),
        ReorderableDragStartListener(index: index, child: const _Handle()),
      ],
    ),
  };
}

/// À côté du menu, qu'elle recouvrirait placée par la liste. Décorative pour
/// les lecteurs d'écran et le clavier : le menu déplace aussi le titre.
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
