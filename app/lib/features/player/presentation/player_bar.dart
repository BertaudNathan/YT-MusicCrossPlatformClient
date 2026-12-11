import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/mini_player.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/playback_mode_buttons.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Mini-lecteur du compte connecté, sous les pages (US-PLAYER-01). Annonce
/// le titre qui commence et explique un titre illisible.
class PlayerBar extends ConsumerWidget {
  const new({this.onOpenQueue, super.key});

  /// Ouvre la file d'attente ; `null` : pas de bouton.
  final VoidCallback? onOpenQueue;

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
        onOpenQueue: onOpenQueue,
        shuffleControl: _shuffleOf(state.queue, player),
        repeatControl: _repeatOf(state.queue, player),
      ),
    );
  }

  static Widget _shuffleOf(PlaybackQueue? queue, PlayerController player) =>
      ShuffleButton(
        shuffled: queue?.shuffled ?? false,
        onPressed: player.toggleShuffle,
      );

  static Widget _repeatOf(PlaybackQueue? queue, PlayerController player) =>
      RepeatButton(
        repeat: queue?.repeat ?? PlaybackRepeat.off,
        onPressed: player.cycleRepeat,
      );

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
      PlaybackFailure.unsupported => l10n.playerFailureUnsupported,
      _ => l10n.playerFailureUnexpected,
    };
