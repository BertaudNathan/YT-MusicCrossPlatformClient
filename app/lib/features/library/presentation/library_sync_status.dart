import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';

/// Ce qu'une page synchronise.
enum SyncSubject { library, playlist }

/// État de la bibliothèque ou de la playlist affichée : en cours de
/// synchronisation, à jour, ou gardée depuis [syncedAt] faute de réseau.
/// Annoncé à chaque changement (accessibilite.md).
class LibrarySyncStatus extends StatelessWidget {
  const new({
    required this.syncedAt,
    required this.sync,
    this.subject = SyncSubject.library,
    super.key,
  });

  final SyncSubject subject;

  /// Fin de la dernière synchronisation réussie, en UTC.
  final DateTime syncedAt;
  final LibrarySyncState sync;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = DateFormat.yMMMMd(Localizations.localeOf(context).toString())
        .add_Hm()
        .format(syncedAt.toLocal());
    final library = subject == SyncSubject.library;
    final message = switch (sync) {
      (syncing: true, failure: _) =>
        library ? l10n.librarySyncing : l10n.playlistSyncing,
      (syncing: false, failure: LibraryFailure.offline) =>
        library
            ? l10n.libraryOfflineSince(date)
            : l10n.playlistOfflineSince(date),
      (syncing: false, failure: _?) =>
        library ? l10n.libraryStaleSince(date) : l10n.playlistStaleSince(date),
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
