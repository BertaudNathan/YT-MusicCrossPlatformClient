import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/full_player.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/presentation/playback_mode_buttons.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';

/// Lecteur plein écran (US-PLAYER-03), ouvert depuis le mini-lecteur. Il le
/// remplace : « Réduire » y ramène.
class FullPlayerPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ouvert directement (lien), les contrôles du système suivent aussi.
    ref.watch(systemControlsLinkProvider);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: AppIconButton(
          icon: Icons.keyboard_arrow_down,
          label: l10n.playerMinimize,
          onPressed: () => _minimize(context),
        ),
        actions: [
          AppIconButton(
            icon: Icons.queue_music,
            label: l10n.playerQueueButtonLabel,
            onPressed: () => unawaited(context.push(AppRoutes.queue)),
          ),
        ],
      ),
      body: const SafeArea(child: _NowPlaying()),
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
    if (track == null) {
      return StateMessage(
        icon: Icons.music_note,
        message: context.l10n.queueEmpty,
        detail: context.l10n.queueEmptyHint,
      );
    }
    final player = ref.read(playerControllerProvider.notifier);
    return FullPlayer(
      title: track.title,
      subtitle: track.artists.join(', '),
      artwork: track.artwork,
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
      shuffleControl: shuffleControlOf(state.queue, player),
      repeatControl: repeatControlOf(state.queue, player),
    );
  }
}
