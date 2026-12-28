import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_actions.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_storage_text.dart';

/// En tête de la page des téléchargements : espace occupé, titres refusés par
/// la limite, et « Supprimer tous les téléchargements » (US-OFFLINE-04).
class DownloadStorageHeader extends ConsumerWidget {
  const new({required this.downloads, super.key});

  final List<Download> downloads;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final refused = downloads
        .where((download) => download.status == DownloadStatus.noRoom)
        .length;
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSizes.spaceSm,
        children: [
          const DownloadStorageText(),
          if (refused > 0) Text(l10n.downloadsNoRoom(refused)),
          AppButton(
            icon: Icons.delete_outline,
            label: l10n.downloadsRemoveAll,
            onPressed: () => _removeAll(context, ref),
            variant: AppButtonVariant.danger,
          ),
        ],
      ),
    );
  }

  Future<void> _removeAll(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ids = {for (final download in downloads) download.id};
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.downloadsRemoveAll,
      message: l10n.downloadsRemoveAllMessage(ids.length),
      confirmLabel: l10n.downloadsRemoveAll,
      cancelLabel: l10n.commonCancel,
    );
    if (confirmed && context.mounted) removeDownloads(context, ref, ids);
  }
}
