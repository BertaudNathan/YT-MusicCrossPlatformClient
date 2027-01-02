import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/mini_player.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/presentation/playback_mode_buttons.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/player/presentation/track_credits.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Mini-lecteur du compte connecté, sous les pages (US-PLAYER-01). Annonce
/// le titre qui commence et explique un titre illisible.
class PlayerBar extends ConsumerWidget {
  const new({this.onOpenQueue, this.onOpenPlayer, super.key});

  /// Ouvre la file d'attente ; `null` : pas de bouton.
  final VoidCallback? onOpenQueue;

  /// Ouvre le lecteur plein écran (US-PLAYER-03).
  final VoidCallback? onOpenPlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(playbackEventsProvider, (_, next) {
      if (next case AsyncData(:final value)) _tell(context, value);
    });
    final state = ref.watch(playerControllerProvider);
    final track = state.track;
    if (track == null) return const SizedBox.shrink();
    final player = ref.read(playerControllerProvider.notifier);
    return SafeArea(
      top: false,
      child: MiniPlayer(
        title: track.title,
        credits: creditsOfTrack(context, track),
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
        onOpenQueue: onOpenQueue,
        onOpenPlayer: onOpenPlayer,
        shuffleControl: shuffleControlOf(state.queue, player),
        repeatControl: repeatControlOf(state.queue, player),
      ),
    );
  }

  static void _tell(BuildContext context, PlaybackEvent event) {
    final l10n = context.l10n;
    switch (event) {
      case TrackStarted(:final track):
        unawaited(
          SemanticsService.sendAnnouncement(
            View.of(context),
            l10n.playerNowPlaying(track.title),
            Directionality.of(context),
          ),
        );
      case TrackFailed(:final failure):
        // Le message (zone active) est lu par les lecteurs d'écran.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(playbackFailureMessage(failure, l10n))),
        );
    }
  }
}

/// Message d'un titre illisible.
String playbackFailureMessage(PlaybackFailure failure, AppLocalizations l10n) =>
    switch (failure) {
      PlaybackFailure.unavailable => l10n.playerFailureUnavailable,
      PlaybackFailure.offline => l10n.playerFailureOffline,
      PlaybackFailure.blocked => l10n.playerFailureBlocked,
      PlaybackFailure.unsupported => l10n.playerFailureUnsupported,
      _ => l10n.playerFailureUnexpected,
    };
