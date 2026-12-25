import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/form_dialog.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/application/edit_playlist.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';
import 'package:ytmusic_client/features/library/presentation/no_kept_library.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';

/// Demande à quelle playlist du compte ajouter [track], l'y ajoute tout de
/// suite sur l'appareil, même hors-ligne, puis l'envoie dès que possible
/// (US-PLAYLIST-02).
Future<void> addToPlaylist(
  BuildContext context,
  WidgetRef ref,
  PlaylistTrack track,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  // Lus avant le choix : la liste d'où vient le titre peut avoir disparu.
  final add = AddToPlaylist(ref.read(playlistEditsProvider));
  final replay = ref.read(outboxReplayProvider.notifier);
  final playlist = await showFormDialog<LibraryPlaylist>(
    context,
    title: l10n.trackAddToPlaylist,
    builder: (_) => const _PlaylistChoice(),
  );
  if (playlist == null) return;
  final added = await add(playlist, [track]) > 0;
  if (added) unawaited(replay.replay());
  // Un SnackBar est aussi annoncé aux lecteurs d'écran.
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        added
            ? l10n.playlistTrackAdded(track.title, playlist.title)
            : l10n.playlistTrackAlreadyThere(track.title, playlist.title),
      ),
    ),
  );
}

/// Demande à quelles playlists du compte ajouter [tracks], sauf [from] où
/// ils sont déjà, de la même façon ; renvoie ce qui a été fait, ou `null` si
/// rien n'a été choisi.
Future<String?> addToPlaylists(
  BuildContext context,
  WidgetRef ref,
  List<PlaylistTrack> tracks, {
  required LibraryId from,
}) async {
  final l10n = context.l10n;
  final add = AddToPlaylist(ref.read(playlistEditsProvider));
  final replay = ref.read(outboxReplayProvider.notifier);
  final chosen = await showFormDialog<List<LibraryPlaylist>>(
    context,
    title: l10n.playlistAddSelection,
    builder: (_) => _PlaylistChoice(several: true, except: from),
  );
  if (chosen == null || chosen.isEmpty) return null;
  final completed = <String>[];
  for (final playlist in chosen) {
    if (await add(playlist, tracks) > 0) completed.add(playlist.title);
  }
  if (completed.isEmpty) {
    final titles = [for (final playlist in chosen) playlist.title];
    return l10n.playlistSelectionAlreadyThere(titles.join(', '));
  }
  unawaited(replay.replay());
  return l10n.playlistSelectionAdded(completed.join(', '));
}

/// Playlists du compte gardées sur l'appareil ; la bibliothèque n'est
/// synchronisée que si elle ne l'a jamais été.
class _PlaylistChoice extends ConsumerWidget {
  const new({this.several = false, this.except});

  /// Vrai pour en cocher plusieurs ; sinon, en toucher une la choisit.
  final bool several;

  /// Playlist qui n'est pas proposée.
  final LibraryId? except;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kept = ref.watch(libraryProvider);
    if (kept.isLoading) return const SizedBox.shrink();
    final library = kept.value;
    if (library == null) {
      return NoKeptLibrary(
        sync: ref.watch(librarySyncProvider),
        onRetry: ref.read(librarySyncProvider.notifier).sync,
      );
    }
    final playlists = [
      for (final playlist in library.playlists)
        if (playlist.id != except) playlist,
    ];
    if (playlists.isEmpty) {
      return StateMessage(
        icon: Icons.queue_music,
        message: context.l10n.libraryNoPlaylists,
        detail: context.l10n.playlistChoiceNone,
      );
    }
    final images = ref.watch(playlistImagesProvider).value ?? const {};
    return several
        ? _SeveralPlaylists(playlists: playlists, images: images)
        : _OnePlaylist(playlists: playlists, images: images);
  }
}

/// [playlists] : en toucher une la choisit.
class _OnePlaylist extends StatelessWidget {
  const new({required this.playlists, required this.images});

  final List<LibraryPlaylist> playlists;
  final Map<LibraryId, PlaylistImage> images;

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    children: [
      for (final playlist in playlists)
        LibraryPlaylistTile(
          playlist: playlist,
          image: images[playlist.id],
          onOpen: () => Navigator.of(context).pop(playlist),
        ),
    ],
  );
}

/// [playlists] à cocher, puis le bouton qui les choisit.
class _SeveralPlaylists extends StatefulWidget {
  const new({required this.playlists, required this.images});

  final List<LibraryPlaylist> playlists;
  final Map<LibraryId, PlaylistImage> images;

  @override
  State<_SeveralPlaylists> createState() => _SeveralPlaylistsState();
}

class _SeveralPlaylistsState extends State<_SeveralPlaylists> {
  final _ticked = <LibraryId>{};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(
        child: ListView(
          shrinkWrap: true,
          children: [for (final p in widget.playlists) _tile(p)],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(AppSizes.spaceMd),
        child: AppButton(
          icon: Icons.playlist_add,
          label: context.l10n.playlistAddConfirm,
          onPressed: _ticked.isEmpty ? null : _choose,
        ),
      ),
    ],
  );

  Widget _tile(LibraryPlaylist playlist) => CheckboxListTile(
    value: _ticked.contains(playlist.id),
    onChanged: (_) => setState(() {
      if (!_ticked.remove(playlist.id)) _ticked.add(playlist.id);
    }),
    secondary: ArtworkImage(
      uri: playlist.artwork?.uri,
      bytes: widget.images[playlist.id]?.bytes,
      placeholder: Icons.queue_music,
    ),
    title: Text(playlist.title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(context.l10n.libraryTrackCount(playlist.trackCount)),
  );

  void _choose() => Navigator.of(context).pop([
    for (final playlist in widget.playlists)
      if (_ticked.contains(playlist.id)) playlist,
  ]);
}
