import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_retention_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_providers.dart';

/// Choix de la durée de conservation des écoutes (US-PRIVACY-05). Absent tant
/// que la durée en place n'est pas connue.
class ListeningRetentionChoices extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(listeningRetentionProvider);
    if (chosen == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.listeningRetentionTitle),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.spaceMd,
          ),
          child: Text(l10n.listeningRetentionDetail),
        ),
        _RetentionRadios(
          chosen: chosen,
          onChosen: (retention) =>
              unawaited(_choose(context, ref, from: chosen, to: retention)),
        ),
      ],
    );
  }

  /// Applique la durée [to] ; plus courte que [from], seulement une fois
  /// confirmée.
  static Future<void> _choose(
    BuildContext context,
    WidgetRef ref, {
    required ListeningRetention from,
    required ListeningRetention to,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    // Pris avant la question : la réponse vaut pour ce compte, pas pour celui
    // qui se connecterait entre-temps.
    final keep = ref.read(keepListeningProvider);
    final first = to.firstYear(ref.read(statsTodayProvider).year);
    if (to.years < from.years && !await _confirm(context, first)) return;
    final message = switch (await keep(to)) {
      RetentionOutcome.applied => null,
      RetentionOutcome.notSaved => l10n.listeningRetentionNotSaved,
      RetentionOutcome.notErased => l10n.listeningRetentionNotErased,
    };
    if (message == null || !messenger.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<bool> _confirm(BuildContext context, int firstYear) {
    final l10n = context.l10n;
    return showConfirmDialog(
      context,
      title: l10n.listeningRetentionShorter,
      message: l10n.listeningRetentionShorterMessage('$firstYear'),
      confirmLabel: l10n.listeningEraseConfirm,
      cancelLabel: l10n.commonCancel,
    );
  }
}

class _RetentionRadios extends StatelessWidget {
  const new({required this.chosen, required this.onChosen});

  final ListeningRetention chosen;
  final void Function(ListeningRetention retention) onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RadioGroup<ListeningRetention>(
      groupValue: chosen,
      onChanged: (retention) {
        if (retention != null && retention != chosen) onChosen(retention);
      },
      child: Column(
        children: [
          for (final (retention, label) in [
            (ListeningRetention.oneYear, l10n.listeningRetentionOne),
            (ListeningRetention.twoYears, l10n.listeningRetentionTwo),
            (ListeningRetention.fiveYears, l10n.listeningRetentionFive),
          ])
            RadioListTile<ListeningRetention>(
              value: retention,
              title: Text(label),
            ),
        ],
      ),
    );
  }
}
