import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_shuffled_playlists.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_page.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';
import 'package:ytmusic_client/features/library/presentation/shuffled_playlists_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../downloads/presentation/download_doubles.dart';
import '../../player/presentation/player_harness.dart';
import '../application/library_fakes.dart';
import '../library_samples.dart';

/// Page d'une playlist branchée sur un dépôt et un lecteur factices.
final class PlaylistPageHarness {
  new(this.repository);

  final FakePlaylistRepository repository;
  final player = PlayerDoubles();
  final images = MemoryKeptPlaylistImages();
  final shuffled = MemoryShuffledPlaylists();
  final edits = FakePlaylistEdits();
  final ratings = FakeTrackRatings();
  final library = FakeLibraryRepository(kept: sampleLibrary);

  Future<void> pump(
    WidgetTester tester, {
    LibraryId? id,
    Locale locale = const Locale('en'),
    ThemeData? theme,
    double textScale = 1,
    bool settle = true,
    bool overLibrary = false,
    DownloadDoubles? downloads,
  }) async {
    final router = _router(id ?? running.id);
    addTearDown(router.dispose);
    if (overLibrary) router.go(AppRoutes.library);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playlistRepositoryProvider.overrideWithValue(repository),
          keptPlaylistImagesProvider.overrideWithValue(images),
          libraryRepositoryProvider.overrideWithValue(library),
          shuffledPlaylistsProvider.overrideWithValue(shuffled),
          playlistEditsProvider.overrideWithValue(edits),
          trackRatingsProvider.overrideWithValue(ratings),
          // Rejeu de la file après une modification : rien à envoyer ici.
          outboxProvider.overrideWithValue(MemoryOutbox()),
          changeSendersProvider.overrideWithValue({}),
          if (downloads != null)
            ...downloads.overrides
          else
            connectivityStatusProvider.overrideWith(
              (ref) => const Stream.empty(),
            ),
          ...player.overrides,
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    );
    if (overLibrary) {
      await tester.pumpAndSettle();
      unawaited(router.push(_pagePath));
    }
    if (settle) await tester.pumpAndSettle();
    await downloads?.start(tester);
  }

  static const _pagePath = '/playlist';

  static GoRouter _router(LibraryId id) => GoRouter(
    initialLocation: _pagePath,
    routes: [
      GoRoute(
        path: _pagePath,
        builder: (context, state) => PlaylistPage(id: id),
      ),
      GoRoute(
        path: AppRoutes.library,
        builder: (context, state) => const Scaffold(body: Text('Library page')),
      ),
      // Pages album et artiste : leur identifiant seulement.
      for (final page in ['/albums/:id', '/artists/:id'])
        GoRoute(
          path: page,
          builder: (_, state) => Text(state.pathParameters['id'] ?? ''),
        ),
    ],
  );

  /// État du lecteur.
  PlaybackState playerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PlaylistPage)))
          .read(playerControllerProvider);
}
