import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/application/export_listening.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_export_providers.dart';

/// Emporter ses données d'écoute (US-PRIVACY-03, droits d'accès et de
/// portabilité), que l'enregistrement soit actif ou arrêté.
class ListeningExportTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    leading: const Icon(Icons.file_download_outlined),
    title: Text(context.l10n.listeningExportTitle),
    subtitle: Text(context.l10n.listeningExportDetail),
    onTap: () => unawaited(_export(context, ref)),
  );

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final format = await showDialog<ListeningExportFormat>(
      context: context,
      builder: (context) => const _FormatDialog(),
    );
    if (format == null || !context.mounted) return;
    final outcome = await ref.read(exportListeningProvider)(
      format,
      title: l10n.listeningExportTitle,
    );
    final message = switch (outcome) {
      ListeningExportOutcome.saved => l10n.listeningExportSaved,
      ListeningExportOutcome.empty => l10n.listeningExportEmpty,
      ListeningExportOutcome.failed => l10n.listeningExportFailed,
      ListeningExportOutcome.cancelled => null,
    };
    if (message == null) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Choix du fichier. Le fichier enregistré n'est plus protégé par l'app :
/// c'est dit avant (rgpd.md).
class _FormatDialog extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.listeningExportTitle),
    contentPadding: const EdgeInsets.symmetric(vertical: AppSizes.spaceSm),
    // Le titre défile aussi : il est long avec un texte agrandi.
    scrollable: true,
    content: ListBody(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
          child: Text(context.l10n.listeningExportWarning),
        ),
        for (final format in ListeningExportFormat.values)
          _FormatChoice(format),
      ],
    ),
    actions: [
      AppButton(
        label: context.l10n.commonCancel,
        onPressed: () => Navigator.of(context).pop(),
        variant: AppButtonVariant.text,
      ),
    ],
  );
}

class _FormatChoice extends StatelessWidget {
  const new(this.format);

  final ListeningExportFormat format;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, detail) = switch (format) {
      .json => (l10n.listeningExportJson, l10n.listeningExportJsonDetail),
      .listensCsv => (
        l10n.listeningExportListens,
        l10n.listeningExportListensDetail,
      ),
      .statsCsv => (l10n.listeningExportStats, l10n.listeningExportStatsDetail),
    };
    return ListTile(
      title: Text(title),
      subtitle: Text(detail),
      onTap: () => Navigator.of(context).pop(format),
    );
  }
}
