import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../player/presentation/player_harness.dart';
import '../stats_fakes.dart';

/// Touche [text], après avoir fait défiler la page jusqu'à lui.
Future<void> tapVisible(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
}

/// Un widget des statistiques, avec une écoute de cette année déjà gardée.
final class ListeningWidget {
  new(this.consent);

  final FakeListeningConsentStore? consent;
  final store = MemoryListeningStore();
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
    await store.save(listeningOf(1, startedAt: DateTime.utc(_year, 6)));
    container = ProviderContainer(
      overrides: [
        ...PlayerDoubles().overrides,
        listeningStoreProvider.overrideWithValue(store),
        listeningConsentStoreProvider.overrideWithValue(consent),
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
    await tester.pumpAndSettle();
  }
}
