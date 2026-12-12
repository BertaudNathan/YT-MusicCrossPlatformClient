import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/queue_track_tile.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/track_credits.dart';

/// Actions de la liste sur la file, par position dans la file.
typedef QueueListActions = ({
  ValueChanged<int> onPlay,
  void Function(int from, int to) onMove,
  ValueChanged<int> onRemove,
});

/// Titre en cours, puis titres à venir, réordonnables au doigt, au clavier
/// (menu de chaque titre) et au lecteur d'écran (US-QUEUE-01 et 03).
class QueueList extends StatelessWidget {
  const new({required this.queue, required this.actions, super.key});

  final PlaybackQueue queue;
  final QueueListActions actions;

  int get _first => queue.index + 1;

  int get _upcoming => queue.entries.length - _first;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      header: _NowPlaying(entry: queue.entries[queue.index]),
      footer: _upcoming == 0 ? const _NothingNext() : null,
      itemCount: _upcoming,
      onReorderItem: (from, to) => actions.onMove(_first + from, _first + to),
      itemBuilder: _tile,
    );
  }

  Widget _tile(BuildContext context, int i) {
    final position = _first + i;
    final entry = queue.entries[position];
    return QueueTrackTile(
      key: ValueKey(entry.key),
      title: entry.track.title,
      credits: creditsOfTrack(context, entry.track),
      pageActions: pageActionsOfTrack(context, entry.track),
      artwork: entry.track.artwork,
      onTap: () => actions.onPlay(position),
      onMoveUp: i > 0 ? () => actions.onMove(position, position - 1) : null,
      onMoveDown: i < _upcoming - 1
          ? () => actions.onMove(position, position + 1)
          : null,
      onRemove: () => actions.onRemove(position),
    );
  }
}

class _NowPlaying extends StatelessWidget {
  const new({required this.entry});

  final QueueEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(text: l10n.queueNowPlaying),
        QueueTrackTile(
          title: entry.track.title,
          credits: creditsOfTrack(context, entry.track),
          pageActions: pageActionsOfTrack(context, entry.track),
          artwork: entry.track.artwork,
        ),
        _Heading(text: l10n.queueUpNext),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSizes.spaceMd,
        AppSizes.spaceMd,
        AppSizes.spaceMd,
        AppSizes.spaceSm,
      ),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _NothingNext extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
      child: Text(context.l10n.queueNothingNext),
    );
  }
}
