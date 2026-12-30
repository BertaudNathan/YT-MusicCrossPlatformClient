import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/presentation/library_liked_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_status.dart';
import 'package:ytmusic_client/features/library/presentation/no_kept_library.dart';

/// Route de la playlist des titres aimés, placée par le routeur sous la
/// garde d'authentification.
final GoRoute likedRoute = GoRoute(
  path: AppRoutes.liked,
  builder: (context, state) => const LikedPage(),
);

/// Titres aimés du compte, comme une playlist automatique, toujours lus sur
/// l'appareil (US-OFFLINE-01). Ils viennent de la bibliothèque : la
/// synchroniser les met à jour.
class LikedPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kept = ref.watch(libraryProvider).value;
    final sync = ref.watch(librarySyncProvider);
    final onSync = ref.read(librarySyncProvider.notifier).sync;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: PageHeading(l10n.likedPlaylistTitle),
        actions: [
          AppIconButton(
            icon: Icons.sync,
            label: l10n.librarySyncButton,
            onPressed: sync.syncing ? null : onSync,
          ),
        ],
      ),
      body: SafeArea(
        child: kept == null
            ? NoKeptLibrary(sync: sync, onRetry: onSync)
            : _LikedView(library: kept, sync: sync, onSync: onSync),
      ),
    );
  }
}

/// Titres aimés gardés : l'état de la synchronisation, puis la liste.
class _LikedView extends StatelessWidget {
  const new({required this.library, required this.sync, required this.onSync});

  final Library library;
  final LibrarySyncState sync;
  final Future<void> Function() onSync;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      LibrarySyncStatus(syncedAt: library.syncedAt, sync: sync),
      Expanded(
        // Tirer la liste vers le bas synchronise aussi, au doigt.
        child: RefreshIndicator(
          onRefresh: onSync,
          child: LibraryLikedList(tracks: library.likedTracks),
        ),
      ),
    ],
  );
}
