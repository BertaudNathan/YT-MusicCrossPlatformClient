import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';

/// Aucune bibliothèque gardée sur l'appareil : la première synchronisation
/// est en cours, ou elle a échoué.
class NoKeptLibrary extends StatelessWidget {
  const new({required this.sync, required this.onRetry, super.key});

  final LibrarySyncState sync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = sync.failure;
    if (sync.syncing || failure == null) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.librarySyncing),
      );
    }
    final offline = failure == LibraryFailure.offline;
    return StateMessage(
      icon: offline ? Icons.cloud_off : Icons.error_outline,
      message: offline
          ? l10n.libraryFirstSyncOffline
          : l10n.libraryFirstSyncFailed,
      actionLabel: l10n.searchRetryButton,
      onAction: onRetry,
    );
  }
}
