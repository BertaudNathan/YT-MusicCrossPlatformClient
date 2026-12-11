import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/core/ui/tokens/app_palette.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

import 'features/auth/application/auth_fakes.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  List<Locale> systemLocales, {
  DisplaySettings settings = const DisplaySettings(),
}) async {
  tester.platformDispatcher.localesTestValue = systemLocales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  // Pas de trousseau en test : aucune session enregistrée.
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionStoreProvider.overrideWithValue(FakeSessionStore()),
        initialDisplaySettingsProvider.overrideWithValue(settings),
      ],
      child: const YtMusicApp(),
    ),
  );
  await tester.pumpAndSettle();
}

BuildContext _page(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first);

void main() {
  group('YtMusicApp', () {
    testWidgets('should display French texts when system language is fr_CA', (
      tester,
    ) async {
      await _pumpApp(tester, const [Locale('fr', 'CA')]);

      expect(find.text('Se connecter avec YouTube Music'), findsOneWidget);
    });

    testWidgets(
      'should display English texts when system language is unsupported',
      (tester) async {
        await _pumpApp(tester, const [Locale('de', 'DE')]);

        expect(find.text('Sign in with YouTube Music'), findsOneWidget);
      },
    );

    testWidgets('should display the chosen language over the system one', (
      tester,
    ) async {
      await _pumpApp(tester, const [
        Locale('en'),
      ], settings: const DisplaySettings(language: AppLocale.of('fr')));

      expect(find.text('Se connecter avec YouTube Music'), findsOneWidget);
    });

    testWidgets('should display the chosen theme', (tester) async {
      await _pumpApp(tester, const [
        Locale('en'),
      ], settings: const DisplaySettings(theme: ThemeChoice.dark));

      expect(
        Theme.of(_page(tester)).scaffoldBackgroundColor,
        AppPalette.dark.background,
      );
    });

    testWidgets('should reduce motion when chosen', (tester) async {
      await _pumpApp(tester, const [
        Locale('en'),
      ], settings: const DisplaySettings(reduceMotion: true));

      expect(MediaQuery.disableAnimationsOf(_page(tester)), isTrue);
    });

    testWidgets('should keep animations by default', (tester) async {
      await _pumpApp(tester, const [Locale('en')]);

      expect(MediaQuery.disableAnimationsOf(_page(tester)), isFalse);
    });

    testWidgets('should meet accessibility guidelines on the start page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const [Locale('en')]);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('should meet contrast guidelines in high contrast', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const [
        Locale('en'),
      ], settings: const DisplaySettings(theme: ThemeChoice.highContrast));

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
