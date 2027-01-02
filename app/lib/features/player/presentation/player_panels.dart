import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_panel.dart';
import 'package:ytmusic_client/features/player/domain/player_panel_store.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_panel_controller.dart';
import 'package:ytmusic_client/features/player/presentation/queue_list.dart';
import 'package:ytmusic_client/features/player/presentation/queue_page.dart';

/// Ouvre ou ferme un panneau du lecteur ; l'état est annoncé
/// « sélectionné ».
class PlayerPanelToggle extends ConsumerWidget {
  const new(this.panel, {super.key});

  final PlayerPanel panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icon, selectedIcon) = switch (panel) {
      PlayerPanel.queue => (Icons.queue_music_outlined, Icons.queue_music),
      PlayerPanel.lyrics => (Icons.lyrics_outlined, Icons.lyrics),
    };
    return IconButton(
      isSelected: ref.watch(playerPanelProvider) == panel,
      icon: Icon(icon),
      selectedIcon: Icon(selectedIcon),
      tooltip: _titleOf(panel, context),
      onPressed: () => ref.read(playerPanelProvider.notifier).toggle(panel),
    );
  }
}

/// Contenu du panneau du lecteur : la file ou les paroles. Celui qu'on ferme
/// reste affiché pendant qu'il se replie.
class PlayerPanelView extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PlayerPanelView> createState() => _PlayerPanelViewState();
}

class _PlayerPanelViewState extends ConsumerState<PlayerPanelView> {
  PlayerPanel _shown = PlayerPanel.queue;

  @override
  Widget build(BuildContext context) {
    final opened = ref.watch(playerPanelProvider);
    _shown = opened ?? _shown;
    // Repliées, les paroles ne suivent plus la musique : Riverpod suspend ce
    // que plus rien n'anime, et aucune n'est demandée.
    return TickerMode(
      enabled: opened != null || _shown != PlayerPanel.lyrics,
      child: Semantics(
        // Le titre et le contenu sont lus l'un après l'autre.
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(),
            Expanded(
              child: switch (_shown) {
                PlayerPanel.queue => const _QueuePanel(),
                PlayerPanel.lyrics => const LyricsPanel(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => Row(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
          child: AppHeading(
            child: Text(
              _titleOf(_shown, context),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
      ),
      if (_shown == PlayerPanel.lyrics) const LyricsFollowButton(),
    ],
  );
}

String _titleOf(PlayerPanel panel, BuildContext context) => switch (panel) {
  PlayerPanel.queue => context.l10n.queueTitle,
  PlayerPanel.lyrics => context.l10n.lyricsTitle,
};

class _QueuePanel extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(playerControllerProvider.select((s) => s.queue));
    return queue == null
        ? StateMessage(
            icon: Icons.queue_music,
            message: context.l10n.queueEmpty,
          )
        : QueueList(
            queue: queue,
            actions: queueListActions(context, ref, queue),
          );
  }
}
