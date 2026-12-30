import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/presentation/add_to_playlist.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/queue_list.dart';
import 'package:ytmusic_client/features/player/presentation/queued_liked_track.dart';

/// File d'attente (US-QUEUE-01 à 03) : titre en cours et titres à venir.
class QueuePage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playerControllerProvider).queue;
    return Scaffold(
      // Aléatoire et répétition sont dans le mini-lecteur, dessous.
      appBar: AppBar(title: PageHeading(context.l10n.queueTitle)),
      body: queue == null
          ? StateMessage(
              icon: Icons.queue_music,
              message: context.l10n.queueEmpty,
              detail: context.l10n.queueEmptyHint,
            )
          : QueueList(
              queue: queue,
              actions: queueListActions(context, ref, queue),
            ),
    );
  }
}

/// Actions de la file, depuis sa page ou le panneau du lecteur plein écran.
QueueListActions queueListActions(
  BuildContext context,
  WidgetRef ref,
  PlaybackQueue queue,
) {
  final player = ref.read(playerControllerProvider.notifier);
  return (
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
    onAddToPlaylist: (queued) {
      final track = playlistTrackOf(queued);
      if (track != null) unawaited(addToPlaylist(context, ref, track));
    },
  );
}
