import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/download_quota.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/byte_size.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_storage_text.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

/// Espace occupé par les téléchargements, qui ouvre leur page, et sa limite
/// (US-OFFLINE-04).
class DownloadStorageChoices extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final quota = ref.watch(downloadSettingsProvider.select((s) => s.quota));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(l10n.settingsDownloadStorage),
          subtitle: const DownloadStorageText(),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(context.push(AppRoutes.downloads)),
        ),
        SectionHeader(l10n.settingsDownloadQuota),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.spaceMd,
          ),
          child: Text(l10n.settingsDownloadQuotaDetail),
        ),
        _QuotaRadios(
          chosen: quota,
          onChosen: (quota) => unawaited(_choose(context, ref, quota)),
        ),
      ],
    );
  }

  /// Applique [quota] ; s'il fait retirer des titres, seulement une fois
  /// confirmé.
  static Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    DownloadQuota quota,
  ) async {
    final settings = ref.read(downloadSettingsProvider.notifier);
    // Attendu s'il s'ouvre encore : sinon rien ne serait confirmé.
    final manager = await ref
        .read(downloadManagerProvider.future)
        .onError((_, _) => null);
    final excess = await manager?.storage.excessOver(quota.bytes) ?? const {};
    if (excess.isNotEmpty) {
      if (!context.mounted) return;
      final l10n = context.l10n;
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.settingsDownloadQuotaLower,
        message: l10n.settingsDownloadQuotaLowerMessage(excess.length),
        confirmLabel: l10n.settingsDownloadQuotaLowerConfirm,
        cancelLabel: l10n.commonCancel,
      );
      if (!confirmed) return;
    }
    await settings.chooseQuota(quota);
    if (excess.isNotEmpty) await manager?.remove(excess);
  }
}

class _QuotaRadios extends StatelessWidget {
  const new({required this.chosen, required this.onChosen});

  final DownloadQuota chosen;
  final void Function(DownloadQuota quota) onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RadioGroup<DownloadQuota>(
      groupValue: chosen,
      onChanged: (quota) {
        if (quota != null) onChosen(quota);
      },
      child: Column(
        children: [
          for (final quota in DownloadQuota.values)
            RadioListTile<DownloadQuota>(
              value: quota,
              title: Text(switch (quota.bytes) {
                null => l10n.settingsDownloadQuotaNone,
                final bytes => formatByteSize(l10n, bytes),
              }),
            ),
        ],
      ),
    );
  }
}
