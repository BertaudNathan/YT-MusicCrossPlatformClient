import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/presentation/library_page.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_creation_providers.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../player/presentation/player_harness.dart';
import '../application/library_fakes.dart';

/// Page de la bibliothèque branchée sur un dépôt et un lecteur factices.
final class LibraryPageHarness {
  new(this.repository);

  final FakeLibraryRepository repository;
  final player = PlayerDoubles();
  final images = MemoryKeptPlaylistImages();
  final ratings = FakeTrackRatings();
  FakePlaylistCreations creations = FakePlaylistCreations();

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          libraryRepositoryProvider.overrideWithValue(repository),
          trackRatingsProvider.overrideWithValue(ratings),
          playlistCreationsProvider.overrideWithValue(creations),
          // Rejeu de la file après une création : rien à envoyer ici.
          outboxProvider.overrideWithValue(MemoryOutbox()),
          changeSendersProvider.overrideWithValue({}),
          connectivityStatusProvider.overrideWith(
            (ref) => const Stream.empty(),
          ),
          keptPlaylistImagesProvider.overrideWithValue(images),
          ...player.overrides,
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LibraryPage(),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  /// État du lecteur.
  PlaybackState playerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(LibraryPage)))
          .read(playerControllerProvider);
}
