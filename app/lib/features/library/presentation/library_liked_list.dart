import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_actions.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_header.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Titres aimés, présentés comme une playlist automatique : son en-tête,
/// « Lire », « Aléatoire » et « Télécharger », puis les titres du plus récent
/// au plus ancien. Un titre touché les lit à partir de lui ; chacun peut être
/// lu ensuite, ajouté à la file ou à une playlist, ou retiré des titres aimés
/// (US-LIBRARY-02). L'app la remplit : ni nom, ni ordre, ni suppression.
class LibraryLikedList extends ConsumerWidget {
  const new({required this.tracks, super.key});

  final List<LikedTrack> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked = [
      for (final track in tracks)
        if (trackResultOf(track) case final result?) (track, result),
    ];
    final results = [for (final (_, result) in liked) result];
    final actions = trackActionsOn(context, ref, results);
    return SplitPage(
      header: _LikedHeader(results: results, actions: actions),
      list: (header) {
        final top = [?header, if (liked.isEmpty) const _NothingLiked()];
        return ListView.builder(
          // Toujours défilable : « tirer pour actualiser » marche aussi vide.
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: top.length + liked.length,
          itemBuilder: (context, index) => index < top.length
              ? top[index]
              : _tileOf(context, ref, actions, liked[index - top.length]),
        );
      },
    );
  }
}

/// En-tête de la playlist des titres aimés et ses actions.
class _LikedHeader extends ConsumerWidget {
  const new({required this.results, required this.actions});

  final List<TrackResult> results;
  final TrackResultActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      children: [
        CatalogPageHeader(
          title: l10n.likedPlaylistTitle,
          artwork: null,
          placeholder: Icons.favorite,
          details: [
            Text(
              likedDetails(results.length, l10n),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        ListenActions(
          title: l10n.likedPlaylistTitle,
          playlist: LibraryId.likedPlaylist,
          tracks: results,
          onPlayInOrder: () => actions.play(results.first),
          downloads: [for (final result in results) ?downloadTrackOf(result)],
        ),
      ],
    );
  }
}

class _NothingLiked extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.favorite_border,
    message: context.l10n.libraryNoLikedTracks,
  );
}

/// Nombre de titres aimés, puis la mention d'une playlist automatique.
String likedDetails(int count, AppLocalizations l10n) => [
  l10n.libraryTrackCount(count),
  l10n.likedPlaylistKind,
].join(l10n.searchDetailsSeparator);

Widget _tileOf(
  BuildContext context,
  WidgetRef ref,
  TrackResultActions actions,
  (LikedTrack, TrackResult) liked,
) {
  final (track, result) = liked;
  return trackTileOf(
    context,
    actions,
    result,
    more: [
      MenuAction(
        label: context.l10n.trackUnlike,
        icon: Icons.heart_broken_outlined,
        onSelected: () => unawaited(rateTrack(ref, track, liked: false)),
      ),
    ],
  );
}

/// Titre aimé, lisible comme un résultat du catalogue. L'API YouTube Data
/// ne distingue pas titre et clip : il est présenté comme un titre.
TrackResult? trackResultOf(LikedTrack track) =>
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
