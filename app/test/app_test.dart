import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';

import 'features/auth/application/auth_fakes.dart';

Future<void> _pumpApp(WidgetTester tester, List<Locale> systemLocales) async {
  tester.platformDispatcher.localesTestValue = systemLocales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  // Pas de trousseau en test : aucune session enregistrée.
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sessionStoreProvider.overrideWithValue(FakeSessionStore())],
      child: const YtMusicApp(),
    ),
  );
  await tester.pumpAndSettle();
}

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
  });
}
