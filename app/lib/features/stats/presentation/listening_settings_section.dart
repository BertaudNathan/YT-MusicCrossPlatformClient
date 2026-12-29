import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Enregistrer ou non l'historique d'écoute (US-PRIVACY-02). Absente là où
/// rien n'est enregistré (web).
class ListeningSettingsSection extends ConsumerWidget {
  const new({super.key});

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
    final erase = choice.option;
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
