import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/pending_change_labels.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/pending_changes_actions.dart';

/// Modifications faites sur l'appareil et pas encore envoyées au compte
/// (US-OFFLINE-06), dans l'ordre : en attente, avec l'heure du prochain
/// essai, ou refusées, à réessayer ou à oublier.
class PendingChangesPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final changes = ref.watch(pendingChangesProvider).value ?? const [];
    final offline =
        ref.watch(connectivityStatusProvider).value ==
        ConnectivityStatus.offline;
    return Scaffold(
      appBar: AppBar(title: PageHeading(context.l10n.pendingChangesTitle)),
      body: SafeArea(
        child: changes.isEmpty
            ? StateMessage(
                icon: Icons.cloud_done,
                message: context.l10n.pendingChangesEmpty,
              )
            : _ChangeList(changes: changes, offline: offline),
      ),
    );
  }
}

class _ChangeList extends StatelessWidget {
  const new({required this.changes, required this.offline});

  final List<PendingChange> changes;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failed = changes.where((change) => change.failed).length;
    final waiting = changes.length - failed;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
        child: ListView(
          children: [
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
                child: Text(
                  [
                    if (failed > 0) l10n.pendingChangesFailed(failed),
                    if (waiting > 0) l10n.pendingChangesWaiting(waiting),
                    if (offline && waiting > 0) l10n.pendingChangesOfflineHint,
                  ].join('\n'),
                ),
              ),
            ),
            for (final change in changes) _ChangeTile(change: change),
          ],
        ),
      ),
    );
  }
}

class _ChangeTile extends ConsumerWidget {
  const new({required this.change});

  final PendingChange change;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = pendingChangeLabelOf(context.l10n, change);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(
            change.failed ? Icons.error_outline : label.icon,
            color: change.failed ? colors.error : null,
          ),
          title: Text(label.text),
          subtitle: Text(_statusOf(context, change)),
        ),
        if (change.failed) _FailedActions(change: change),
      ],
    );
  }

  static String _statusOf(BuildContext context, PendingChange change) {
    final l10n = context.l10n;
    final next = change.nextAttemptAt;
    if (change.failed) return l10n.pendingChangeFailedStatus;
    if (next == null) return l10n.pendingChangeWaitingStatus;
    final locale = Localizations.localeOf(context).toString();
    return l10n.pendingChangeRetryAt(
      DateFormat.Hm(locale).format(next.toLocal()),
    );
  }
}

/// Une modification refusée : la réessayer ou l'oublier.
class _FailedActions extends ConsumerWidget {
  const new({required this.change});

  final PendingChange change;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSizes.spaceMd),
      child: OverflowBar(
        alignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => forgetChange(context, ref, change),
            child: Text(l10n.pendingChangeForget),
          ),
          TextButton(
            onPressed: () => retryChange(ref, change),
            child: Text(l10n.pendingChangeRetry),
          ),
        ],
      ),
    );
  }
}
