import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/domain/download_id.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';

/// État du téléchargement d'un titre, à côté de lui : un pictogramme propre à
/// chaque état, nommé pour les lecteurs d'écran, ou un anneau qui se remplit.
/// Rien pour un titre qui n'est pas téléchargé.
class DownloadBadge extends ConsumerWidget {
  const new({required this.id, super.key});

  final DownloadId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(
      downloadStatusesProvider.select((statuses) => statuses[id]),
    );
    return switch (status) {
      null => const SizedBox.shrink(),
      DownloadStatus.waiting => _Progress(id: id),
      DownloadStatus.done => Icon(
        Icons.download_done,
        semanticLabel: l10n.downloadStatusDone,
      ),
      DownloadStatus.failed => Icon(
        Icons.error_outline,
        semanticLabel: l10n.downloadStatusFailed,
      ),
      DownloadStatus.noRoom => Icon(
        Icons.disc_full_outlined,
        semanticLabel: l10n.downloadStatusNoRoom,
      ),
    };
  }
}

class _Progress extends ConsumerWidget {
  const new({required this.id});

  final DownloadId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // En pour cent : inutile de redessiner plus souvent.
    final percent = ref.watch(
      downloadProgressProvider.select(
        (progress) => switch (progress.value?[id]) {
          final part? => (part * 100).round(),
          null => null,
        },
      ),
    );
    if (percent == null) {
      return Icon(Icons.downloading, semanticLabel: l10n.downloadStatusWaiting);
    }
    return Semantics(
      label: l10n.downloadStatusProgress(percent),
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: AppSizes.spaceLg,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spaceXs),
            child: CircularProgressIndicator(value: percent / 100),
          ),
        ),
      ),
    );
  }
}
