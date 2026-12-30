import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_export_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_retention_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../player/presentation/player_harness.dart';
import '../stats_fakes.dart';

/// Touche [text], après avoir fait défiler la page jusqu'à lui.
Future<void> tapVisible(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
}

/// Un widget des statistiques, avec [events] déjà gardées : par défaut, une
/// écoute de cette année.
final class ListeningWidget {
  new(
    this.consent, {
    this.events,
    this.now,
    this.opening = false,
    this.closed = false,
    this.finder,
  });

  /// La base de l'espace est fermée.
  final bool closed;

  /// Images connues de l'appareil ; `null` : aucune.
  final StatsArtworkFinder? finder;

  /// Heure de l'appareil ; par défaut, en juin de cette année.
  final DateTime? now;

  /// L'espace du compte ne finit pas de s'ouvrir.
  final bool opening;

  final List<ListeningEvent>? events;
  final FakeListeningConsentStore? consent;

  /// Durée de conservation : sans espace, il n'y en a pas.
  late final FakeListeningRetentionStore? retention = consent == null
      ? null
      : FakeListeningRetentionStore();
  final store = MemoryListeningStore();
  final saver = FakeExportFileSaver();
  final int _year = DateTime.now().year;
  late final ProviderContainer container;

  ListeningConsent get state => container.read(listeningConsentProvider);

  Future<int> kept() async => (await store.ofYear(_year)).length;

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) async {
    final kept = [listeningOf(1, startedAt: DateTime.utc(_year, 6))];
    for (final event in events ?? kept) {
      await store.save(event);
    }
    container = ProviderContainer(
      overrides: [
        ...PlayerDoubles().overrides,
        openSpaceProvider.overrideWith(
          (ref) => opening ? Completer<Never>().future : null,
        ),
        clockProvider.overrideWithValue(
          FixedClock(now ?? DateTime.utc(_year, 6, 15)),
        ),
        statsArtworkFinderProvider.overrideWithValue(finder),
        listeningStoreProvider.overrideWithValue(
          closed ? ClosedListeningStore() : store,
        ),
        exportFileSaverProvider.overrideWithValue(saver),
        deviceRegionProvider.overrideWithValue('fr-FR'),
        listeningConsentStoreProvider.overrideWithValue(consent),
        listeningRetentionStoreProvider.overrideWithValue(retention),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );
    // Un indicateur d'attente tourne sans fin.
    if (opening) return await tester.pump();
    await tester.pumpAndSettle();
  }
}
