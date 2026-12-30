import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_erasure.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_export_tile.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_retention_choices.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Enregistrer ou non l'historique d'écoute (US-PRIVACY-02), le relire,
/// l'exporter (US-PRIVACY-03), le supprimer (US-PRIVACY-04) et choisir combien
/// de temps il est gardé (US-PRIVACY-05). Absente là où rien n'est enregistré
/// (web).
class ListeningSettingsSection extends ConsumerWidget {
  const new({required this.onOpenHistory, super.key});

  /// Ouvre la liste des écoutes enregistrées.
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(listeningConsentProvider);
    if (consent == ListeningConsent.unavailable) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.settingsListeningTitle),
        SwitchListTile(
          value: consent == ListeningConsent.allowed,
          onChanged: (record) =>
              unawaited(record ? _allow(context, ref) : _stop(context, ref)),
          title: Text(l10n.settingsListeningRecord),
          subtitle: Text(l10n.settingsListeningRecordDetail),
        ),
        ListTile(
          leading: const Icon(Icons.history),
          title: Text(l10n.listeningHistoryTitle),
          subtitle: Text(l10n.listeningHistoryDetail),
          onTap: onOpenHistory,
        ),
        const ListeningExportTile(),
        // Supprimer ne dépend pas du réglage, et n'y touche pas.
        ListTile(
          title: Text(l10n.listeningEraseTitle),
          leading: const Icon(Icons.delete_outline),
          onTap: () => unawaited(_erase(context, ref)),
        ),
        const ListeningRetentionChoices(),
      ],
    );
  }

  Future<void> _allow(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.listeningChoiceNotSaved;
    if (await ref.read(listeningConsentProvider.notifier).allow()) return;
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  /// Confirme l'arrêt et propose de supprimer ce qui est déjà enregistré
  /// (rgpd.md, droit d'opposition).
  Future<void> _stop(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showConfirmWithOptionDialog(
      context,
      title: l10n.listeningStopTitle,
      message: l10n.listeningStopMessage,
      confirmLabel: l10n.listeningStopConfirm,
      cancelLabel: l10n.commonCancel,
      optionLabel: l10n.listeningStopErase,
      optionDetail: l10n.listeningStopEraseDetail,
    );
    if (choice == null || !context.mounted) return;
    await _apply(messenger, l10n, ref, erase: choice.option);
  }

  Future<void> _erase(BuildContext context, WidgetRef ref) => confirmErasure(
    context,
    ref,
    const EveryListen(),
    title: context.l10n.listeningEraseTitle,
    message: context.l10n.listeningEraseMessage,
    done: context.l10n.listeningErased,
  );

  Future<void> _apply(
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
    WidgetRef ref, {
    required bool erase,
  }) async {
    final done = await ref.read(stopListeningProvider)(erase: erase);
    if (done && !erase) return;
    final message = switch ((done, erase)) {
      (true, _) => l10n.listeningErased,
      (false, true) => l10n.listeningEraseFailed,
      (false, false) => l10n.listeningChoiceNotSaved,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}
