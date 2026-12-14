import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';

/// État de la bibliothèque affichée : en cours de synchronisation, à jour,
/// ou gardée depuis [syncedAt] faute de réseau. Annoncé à chaque changement
/// (accessibilite.md).
class LibrarySyncStatus extends StatelessWidget {
  const new({required this.syncedAt, required this.sync, super.key});

  /// Fin de la dernière synchronisation réussie, en UTC.
  final DateTime syncedAt;
  final LibrarySyncState sync;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = DateFormat.yMMMMd(Localizations.localeOf(context).toString())
        .add_Hm()
        .format(syncedAt.toLocal());
    final message = switch (sync) {
      (syncing: true, failure: _) => l10n.librarySyncing,
      (syncing: false, failure: LibraryFailure.offline) =>
        l10n.libraryOfflineSince(date),
      (syncing: false, failure: _?) => l10n.libraryStaleSince(date),
      (syncing: false, failure: null) => l10n.librarySyncedAt(date),
    };
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSizes.spaceMd,
          vertical: AppSizes.spaceSm,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Text(message, style: Theme.of(context).textTheme.bodySmall),
        ),
      ),
    );
  }
}
