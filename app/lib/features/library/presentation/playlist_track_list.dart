import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_header.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';

/// En-tête d'une playlist, « Lire » et « Aléatoire », puis ses titres dans
/// son ordre : un titre touché la lit à partir de lui ; chacun peut être lu
/// ensuite ou ajouté à la file, comme dans les résultats de recherche.
class PlaylistTrackList extends ConsumerWidget {
  const new({required this.details, super.key});

  final PlaylistDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = [for (final track in details.tracks) ?trackResultOf(track)];
    final actions = trackActionsOn(context, ref, results);
    return readableWidth(
      ListView.builder(
        // Toujours défilable : « tirer pour actualiser » marche aussi vide.
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: results.length + 2,
        itemBuilder: (context, index) => switch (index) {
          0 => _PlaylistHeader(details: details),
          1 when results.isEmpty => StateMessage(
            icon: Icons.queue_music,
            message: context.l10n.playlistNoTracks,
          ),
          1 => _PlayButtons(
            onPlay: () => actions.play(results.first),
            onShuffle: () => _shuffle(ref, results),
          ),
          _ => trackTileOf(context, actions, results[index - 2]),
        },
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

class _PlayButtons extends StatelessWidget {
  const new({required this.onPlay, required this.onShuffle});

  final VoidCallback onPlay;
  final VoidCallback onShuffle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spaceSm),
    child: Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSizes.spaceSm,
      runSpacing: AppSizes.spaceSm,
      children: [
        AppButton(label: context.l10n.playlistPlayButton, onPressed: onPlay),
        AppButton(
          label: context.l10n.playlistShuffleButton,
          onPressed: onShuffle,
          variant: AppButtonVariant.secondary,
        ),
      ],
    ),
  );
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
