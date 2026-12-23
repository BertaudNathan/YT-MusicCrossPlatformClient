import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_page.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../player/presentation/player_harness.dart';
import '../application/library_fakes.dart';
import '../library_samples.dart';

/// Page d'une playlist branchée sur un dépôt et un lecteur factices.
final class PlaylistPageHarness {
  new(this.repository);

  final FakePlaylistRepository repository;
  final player = PlayerDoubles();
  final images = MemoryKeptPlaylistImages();

  Future<void> pump(
    WidgetTester tester, {
    LibraryId? id,
    Locale locale = const Locale('en'),
    ThemeData? theme,
    double textScale = 1,
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playlistRepositoryProvider.overrideWithValue(repository),
          keptPlaylistImagesProvider.overrideWithValue(images),
          ...player.overrides,
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: PlaylistPage(id: id ?? running.id),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  /// État du lecteur.
  PlaybackState playerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(PlaylistPage)))
          .read(playerControllerProvider);
}
