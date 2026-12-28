import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_rearrangement.dart';
import 'package:ytmusic_client/features/library/presentation/add_to_playlist.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_editor_rows.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_selection_bar.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';

/// Mode édition des titres d'une playlist (US-PLAYLIST-03). Déplacer et
/// retirer ne changent qu'un brouillon, enregistré d'un coup par « Valider ».
/// Aimer et ajouter à d'autres playlists, qui ne touchent pas celle-ci,
/// s'appliquent tout de suite.
class PlaylistEditor extends ConsumerStatefulWidget {
  const new({
    required this.details,
    required this.header,
    required this.onClose,
    super.key,
  });

  final PlaylistDetails details;
  final Widget header;

  /// Quitte le mode édition, avec les titres enregistrés, ou `null` si rien
  /// ne change.
  final ValueChanged<List<PlaylistTrack>?> onClose;

  @override
  ConsumerState<PlaylistEditor> createState() => _PlaylistEditorState();
}

class _PlaylistEditorState extends ConsumerState<PlaylistEditor> {
  late PlaylistRearrangement _draft = PlaylistRearrangement.of(widget.details);

  /// Effet de la dernière action sur la sélection, jusqu'au prochain geste.
  /// Un SnackBar couvrirait la barre.
  String? _done;

  @override
  void didUpdateWidget(PlaylistEditor old) {
    super.didUpdateWidget(old);
    // Synchronisée pendant l'édition : le brouillon s'applique à la nouvelle.
    if (!identical(old.details, widget.details)) {
      _draft = _draft.rebased(widget.details);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_leave());
      },
      child: readableWidth(
        Column(
          children: [
            Expanded(
              child: PlaylistEditorRows(
                header: widget.header,
                draft: _draft,
                onChanged: _change,
                onRemove: (index) =>
                    unawaited(_remove(1, () => _draft.withoutAt(index))),
              ),
            ),
            _bar(context),
          ],
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) {
    final count = _draft.chosen.length;
    return PlaylistSelectionBar(
      status: _done ?? context.l10n.playlistSelectedCount(count),
      onSave: () => unawaited(_save()),
      onCancel: () => widget.onClose(null),
      onRemove: count == 0
          ? null
          : () => unawaited(
              _remove(count, () => _draft.without(_draft.selected)),
            ),
      more: [
        MenuAction(
          label: context.l10n.playlistSelectAll,
          icon: Icons.select_all,
          onSelected: () =>
              _change(_draft.selecting([for (final t in _draft.tracks) t.row])),
        ),
        ..._selectionActions(enabled: count > 0),
      ],
    );
  }

  void _change(PlaylistRearrangement draft) => setState(() {
    _draft = draft;
    _done = null;
  });

  /// Actions du menu sur les titres choisis.
  List<MenuAction> _selectionActions({required bool enabled}) {
    final l10n = context.l10n;
    // Écoutés ici : lus seulement au toucher, ils ne seraient pas chargés.
    final liked = ref.watch(likedTrackIdsProvider);
    void like() {
      final others = _draft.chosen.where((t) => !liked.contains(t.id));
      unawaited(_rate(others, liked: true));
    }

    void unlike() => unawaited(_rate(_draft.chosen, liked: false));
    return [
      for (final (label, icon, onSelected) in [
        (l10n.playlistLikeSelection, Icons.favorite, like),
        (l10n.playlistUnlikeSelection, Icons.heart_broken_outlined, unlike),
        (l10n.playlistAddSelection, Icons.playlist_add, _add),
        (l10n.queueMoveUp, Icons.arrow_upward, () => _shift(-1)),
        (l10n.queueMoveDown, Icons.arrow_downward, () => _shift(1)),
      ])
        MenuAction(
          label: label,
          icon: icon,
          onSelected: onSelected,
          enabled: enabled,
        ),
    ];
  }

  /// Déplace la sélection sans la glisser.
  void _shift(int step) {
    final first = _draft.chosen.first;
    final index = _draft.tracks.indexOf(first);
    _change(_draft.shifted(index, step));
    announceMove(context, _draft.tracks, first);
  }

  /// Retire [count] titres du brouillon, une fois confirmé.
  Future<void> _remove(
    int count,
    PlaylistRearrangement Function() removed,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.playlistRemoveTitle(count),
      message: l10n.playlistRemoveMessage(count),
      confirmLabel: l10n.playlistRemoveConfirm,
      cancelLabel: l10n.commonCancel,
    );
    if (confirmed && mounted) _change(removed());
  }

  /// Aime les titres [tracks], une fois chacun, ou ne les aime plus.
  Future<void> _rate(
    Iterable<PlaylistTrack> tracks, {
    required bool liked,
  }) async {
    final l10n = context.l10n;
    final once = {for (final track in tracks) track.id: track};
    await rateTracks(ref, [
      for (final track in once.values)
        LikedTrack(
          id: track.id,
          title: track.title,
          artists: track.artists,
          album: track.album,
          duration: track.duration,
          artwork: track.artwork,
        ),
    ], liked: liked);
    _say(liked ? l10n.playlistSelectionLiked : l10n.playlistSelectionUnliked);
  }

  Future<void> _add() async => _say(
    await addToPlaylists(
      context,
      ref,
      _draft.chosen,
      from: widget.details.playlist.id,
    ),
  );

  void _say(String? done) {
    if (mounted && done != null) setState(() => _done = done);
  }

  Future<void> _save() async {
    final edits = _draft.edits;
    if (edits.isEmpty) return widget.onClose(null);
    final playlist = widget.details.playlist;
    final message = context.l10n.playlistEditedMessage(playlist.title);
    final messenger = ScaffoldMessenger.of(context);
    final saved = arrangePlaylist(ref, edits);
    widget.onClose(_draft.tracks);
    await saved;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Le geste retour quitte l'édition, pas la page, et ne perd pas de
  /// changement sans prévenir.
  Future<void> _leave() async {
    final l10n = context.l10n;
    final left =
        _draft.edits.isEmpty ||
        await showConfirmDialog(
          context,
          title: l10n.playlistDiscardTitle,
          message: l10n.playlistDiscardMessage,
          confirmLabel: l10n.playlistDiscardConfirm,
          cancelLabel: l10n.commonCancel,
        );
    if (left && mounted) widget.onClose(null);
  }
}
