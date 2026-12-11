import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/queue_list.dart';
import 'package:ytmusic_client/features/player/presentation/queue_mode_buttons.dart';

/// File d'attente (US-QUEUE-01 à 04) : titre en cours, titres à venir,
/// aléatoire et répétition.
class QueuePage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playerControllerProvider).queue;
    final player = ref.read(playerControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.queueTitle),
        actions: [
          if (queue != null)
            QueueModeButtons(
              shuffled: queue.shuffled,
              repeat: queue.repeat,
              onShuffle: player.toggleShuffle,
              onRepeat: player.cycleRepeat,
            ),
        ],
      ),
      body: queue == null
          ? StateMessage(
              icon: Icons.queue_music,
              message: context.l10n.queueEmpty,
              detail: context.l10n.queueEmptyHint,
            )
          : QueueList(queue: queue, actions: _actions(context, player, queue)),
    );
  }

  static QueueListActions _actions(
    BuildContext context,
    PlayerController player,
    PlaybackQueue queue,
  ) => (
    onPlay: (position) => unawaited(player.jumpTo(position)),
    onMove: player.moveInQueue,
    onRemove: (position) {
      final title = queue.entries[position].track.title;
      player.removeFromQueue(position);
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          context.l10n.queueRemoved(title),
          Directionality.of(context),
        ),
      );
    },
  );
}
