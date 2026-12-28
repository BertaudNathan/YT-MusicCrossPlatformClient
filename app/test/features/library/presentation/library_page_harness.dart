import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_saved_items.dart';
import 'package:ytmusic_client/features/library/presentation/library_page.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/liked_page.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_creation_providers.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';
import 'package:ytmusic_client/features/library/presentation/saved_items_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../downloads/presentation/download_doubles.dart';
import '../../player/presentation/player_harness.dart';
import '../application/library_fakes.dart';

/// Page de la bibliothèque branchée sur un dépôt et un lecteur factices ;
/// les pages album et artiste ne montrent que leur identifiant.
final class LibraryPageHarness {
  new(this.repository);

  final FakeLibraryRepository repository;
  final player = PlayerDoubles();
  final images = MemoryKeptPlaylistImages();
  final ratings = FakeTrackRatings();
  FakePlaylistCreations creations = FakePlaylistCreations();

  /// Albums et artistes enregistrés.
  final saved = MemorySavedItems();
  late final GoRouter _router;

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
    bool settle = true,
    List<SavedItem> saving = const [],
    DownloadDoubles? downloads,
  }) async {
    await tester.runAsync(() async {
      for (final item in saving) {
        await saved.save(item);
      }
    });
    _router = GoRouter(routes: _routes);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          libraryRepositoryProvider.overrideWithValue(repository),
          trackRatingsProvider.overrideWithValue(ratings),
          playlistCreationsProvider.overrideWithValue(creations),
          // Rejeu de la file après une création : rien à envoyer ici.
          outboxProvider.overrideWithValue(MemoryOutbox()),
          changeSendersProvider.overrideWithValue({}),
          if (downloads != null)
            ...downloads.overrides
          else
            connectivityStatusProvider.overrideWith(
              (ref) => const Stream.empty(),
            ),
          keptPlaylistImagesProvider.overrideWithValue(images),
          savedItemsStoreProvider.overrideWithValue(saved),
          ...player.overrides,
        ],
        child: MaterialApp.router(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _router,
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
    await downloads?.start(tester);
  }

  /// Chemin affiché.
  String get path =>
      _router.routerDelegate.currentConfiguration.last.matchedLocation;

  /// État du lecteur, quelle que soit la page ouverte.
  PlaybackState playerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
          .read(playerControllerProvider);
}

/// Ouvre la playlist des titres aimés, en tête des playlists.
Future<void> openLikedSongs(WidgetTester tester) async {
  await tester.tap(find.text('Liked songs'));
  await tester.pumpAndSettle();
}

final _routes = <RouteBase>[
  GoRoute(path: '/', builder: (_, _) => const LibraryPage()),
  likedRoute,
  for (final page in ['/albums/:id', '/artists/:id'])
    GoRoute(
      path: page,
      builder: (_, state) => Text(state.pathParameters['id'] ?? ''),
    ),
];
