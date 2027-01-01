import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/full_player.dart';
import 'package:ytmusic_client/core/ui/components/side_panel_layout.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/presentation/add_to_playlist.dart';
import 'package:ytmusic_client/features/library/presentation/like_track_button.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/presentation/playback_mode_buttons.dart';
import 'package:ytmusic_client/features/player/presentation/playback_resume.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_shortcuts.dart';
import 'package:ytmusic_client/features/player/presentation/queue_list.dart';
import 'package:ytmusic_client/features/player/presentation/queue_page.dart';
import 'package:ytmusic_client/features/player/presentation/queue_panel_controller.dart';
import 'package:ytmusic_client/features/player/presentation/queued_liked_track.dart';
import 'package:ytmusic_client/features/player/presentation/track_credits.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Lecteur plein écran (US-PLAYER-03), ouvert depuis le mini-lecteur. Il le
/// remplace : « Réduire » y ramène. La file se déplie à droite (écran large)
/// ou en dessous (téléphone) et reste ouverte ou fermée d'une visite à
/// l'autre.
class FullPlayerPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ouvert directement (lien), les contrôles du système suivent aussi.
    ref
      ..watch(systemControlsLinkProvider)
      ..watch(playbackResumeProvider)
      ..watch(listeningRecorderProvider);
    final l10n = context.l10n;
    return PlayerShortcuts(
      child: Scaffold(
        appBar: AppBar(
          leading: AppIconButton(
            icon: Icons.keyboard_arrow_down,
            label: l10n.playerMinimize,
            onPressed: () => _minimize(context),
          ),
          actions: const [_AddCurrent(), _LikeCurrent(), _QueueToggle()],
        ),
        body: SafeArea(
          child: SidePanelLayout(
            open: ref.watch(queuePanelOpenProvider),
            body: const _NowPlaying(),
            panel: const _QueuePanel(),
            onFold: ref.read(queuePanelOpenProvider.notifier).toggle,
          ),
        ),
      ),
    );
  }

  static void _minimize(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }
}

class _NowPlaying extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerControllerProvider);
    final track = state.track;
    if (track == null) return const _NothingPlays();
    final player = ref.read(playerControllerProvider.notifier);
    final queue = state.queue;
    return FullPlayer(
      title: track.title,
      credits: creditsOfTrack(context, track),
      artworks: queue == null
          ? [track.artwork]
          : [for (final queued in queue.tracks) queued.artwork],
      queuePosition: queue?.index ?? 0,
      onJump: (position) => unawaited(player.jumpTo(position)),
      playing: state.status == PlaybackStatus.playing,
      loading: state.status == PlaybackStatus.loading,
      position: state.position,
      duration: state.duration,
      onPrevious: () => unawaited(player.previous()),
      onToggle: () => unawaited(player.toggle()),
      onNext: state.queue?.hasNext ?? false
          ? () => unawaited(player.next())
          : null,
      onSeek: (position) => unawaited(player.seek(position)),
      onSwipeUp: () => _unfoldQueue(ref),
      onSwipeDown: () => _foldQueueOrMinimize(context, ref),
      shuffleControl: shuffleControlOf(state.queue, player),
      repeatControl: repeatControlOf(state.queue, player),
    );
  }

  // Balayages du lecteur (US-QUEUE-06, US-PLAYER-09).
  static void _unfoldQueue(WidgetRef ref) {
    if (!ref.read(queuePanelOpenProvider)) {
      ref.read(queuePanelOpenProvider.notifier).toggle();
    }
  }

  static void _foldQueueOrMinimize(BuildContext context, WidgetRef ref) {
    if (ref.read(queuePanelOpenProvider)) {
      ref.read(queuePanelOpenProvider.notifier).toggle();
    } else {
      FullPlayerPage._minimize(context);
    }
  }
}

/// Rien en lecture : le lecteur explique comment lancer un titre.
class _NothingPlays extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.music_note,
    message: context.l10n.queueEmpty,
    detail: context.l10n.queueEmptyHint,
  );
}

/// « Ajouter à une playlist » pour le titre en cours, s'il y en a un.
class _AddCurrent extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(playerControllerProvider.select((s) => s.track));
    final track = current == null ? null : playlistTrackOf(current);
    return track == null
        ? const SizedBox.shrink()
        : AdaptiveActionButton(
            icon: Icons.playlist_add,
            label: context.l10n.trackAddToPlaylist,
            onPressed: () => unawaited(addToPlaylist(context, ref, track)),
          );
  }
}

/// « J'aime » du titre en cours, s'il y en a un.
class _LikeCurrent extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(playerControllerProvider.select((s) => s.track));
    final liked = track == null ? null : likedTrackOf(track);
    return liked == null
        ? const SizedBox.shrink()
        : LikeTrackButton(track: liked);
  }
}

/// Ouvre ou ferme le panneau de la file ; l'état est annoncé « sélectionné ».
class _QueueToggle extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    isSelected: ref.watch(queuePanelOpenProvider),
    icon: const Icon(Icons.queue_music_outlined),
    selectedIcon: const Icon(Icons.queue_music),
    tooltip: context.l10n.playerQueueButtonLabel,
    onPressed: ref.read(queuePanelOpenProvider.notifier).toggle,
  );
}

class _QueuePanel extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playerControllerProvider.select((s) => s.queue));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
          child: Text(
            context.l10n.queueTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: queue == null
              ? StateMessage(
                  icon: Icons.queue_music,
                  message: context.l10n.queueEmpty,
                )
              : QueueList(
                  queue: queue,
                  actions: queueListActions(context, ref, queue),
                ),
        ),
      ],
    );
  }
}
