import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';

/// Indicateur des modifications pas encore synchronisées (US-OFFLINE-06),
/// au-dessus du mini-lecteur : il ouvre leur détail. Affiché quand une
/// modification est refusée, ou attend faute de serveur ; pas pendant un
/// envoi ordinaire, qui ne dure qu'un instant.
class PendingChangesBar extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final changes = ref.watch(pendingChangesProvider).value ?? const [];
    final offline =
        ref.watch(connectivityStatusProvider).value ==
        ConnectivityStatus.offline;
    final text = _summaryOf(context, changes, offline: offline);
    if (text == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      // Hors de toute page (`PlayerShell`) : pas de `Scaffold` pour en fournir.
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: ListTile(
          dense: true,
          leading: const Icon(Icons.sync_problem),
          title: Text(text),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.pendingChanges),
          contentPadding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.spaceMd,
          ),
        ),
      ),
    );
  }

  static String? _summaryOf(
    BuildContext context,
    List<PendingChange> changes, {
    required bool offline,
  }) {
    final l10n = context.l10n;
    final failed = changes.where((change) => change.failed).length;
    if (failed > 0) return l10n.pendingChangesFailed(failed);
    final waiting = changes.length;
    final stuck = changes.any((change) => change.attempts > 0);
    if (waiting > 0 && (offline || stuck)) {
      return l10n.pendingChangesWaiting(waiting);
    }
    return null;
  }
}
