import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_actions.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';

/// « Télécharger » tout un album ou une playlist (US-OFFLINE-02), puis
/// « Annuler le téléchargement », avec son avancement, et enfin « Supprimer
/// les téléchargements », après confirmation.
class DownloadAllButton extends ConsumerWidget {
  const new({required this.title, required this.tracks, super.key});

  /// Nom de l'album ou de la playlist.
  final String title;

  final List<DownloadTrack> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final statuses = ref.watch(downloadStatusesProvider);
    // Un titre peut être deux fois dans une playlist.
    final byId = {for (final track in tracks) track.id: track};
    final waiting = _having(DownloadStatus.waiting, statuses);
    final done = _having(DownloadStatus.done, statuses);
    if (waiting.isNotEmpty) {
      return AdaptiveActionButton(
        icon: Icons.downloading,
        label: l10n.downloadAllCancel(done.length, byId.length),
        // Ce qui est déjà téléchargé est gardé.
        onPressed: () => removeDownloads(context, ref, waiting),
      );
    }
    final missing = [
      for (final track in byId.values)
        if (!done.contains(track.id)) track,
    ];
    return AdaptiveActionButton(
      icon: missing.isEmpty ? Icons.download_done : Icons.download_outlined,
      label: missing.isEmpty ? l10n.downloadAllRemove : l10n.downloadAllButton,
      onPressed: () => missing.isEmpty
          ? _confirmRemoval(context, ref, done)
          : downloadTracks(context, ref, missing),
    );
  }

  Set<DownloadId> _having(
    DownloadStatus status,
    Map<DownloadId, DownloadStatus> statuses,
  ) => {
    for (final track in tracks)
      if (statuses[track.id] == status) track.id,
  };

  Future<void> _confirmRemoval(
    BuildContext context,
    WidgetRef ref,
    Set<DownloadId> ids,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.downloadAllRemove,
      message: l10n.downloadAllRemoveMessage(ids.length, title),
      confirmLabel: l10n.downloadAllRemove,
      cancelLabel: l10n.commonCancel,
    );
    if (confirmed && context.mounted) removeDownloads(context, ref, ids);
  }
}
