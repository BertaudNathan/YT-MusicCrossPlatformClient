import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/legal/presentation/legal_document.dart';
import 'package:ytmusic_client/features/legal/presentation/legal_page.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester,
  LegalDocument document, {
  Locale locale = const Locale('en'),
  VoidCallback? onClose,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: LegalPage(document: document, onClose: onClose ?? () {}),
    ),
  );
}

Future<void> _expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  testWidgets('should scroll with the keyboard on desktop', (tester) async {
    await _pump(tester, LegalDocument.privacyPolicy);

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();

    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(page.position.pixels, greaterThan(0));
  }, variant: TargetPlatformVariant.desktop());

  group('LegalPage', () {
    final titles = {
      LegalDocument.privacyPolicy: 'Privacy policy',
      LegalDocument.legalNotice: 'Legal notice',
      LegalDocument.accessibilityStatement: 'Accessibility statement',
    };

    for (final MapEntry(key: document, value: title) in titles.entries) {
      testWidgets('should show the $title as a page title', (tester) async {
        await _pump(tester, document);

        expect(find.text(title), findsOneWidget);
      });

      testWidgets('should meet accessibility guidelines on the $title', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, document);

        await _expectAccessible(tester);
        handle.dispose();
      });

      testWidgets('should not overflow the $title at 200 % text', (
        tester,
      ) async {
        await _pump(tester, document, textScale: 2);

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('should mark each section heading as a header', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, LegalDocument.privacyPolicy);

      expect(
        tester.getSemantics(find.text('Who is responsible')),
        matchesSemantics(isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('should say who publishes the app and how to reach them', (
      tester,
    ) async {
      await _pump(tester, LegalDocument.legalNotice);

      expect(find.textContaining('Nathan Bertaud'), findsWidgets);
      expect(
        find.textContaining(
          'github.com/BertaudNathan/YT-MusicCrossPlatformClient/issues',
        ),
        findsWidgets,
      );
    });

    testWidgets('should state that no audit has been done yet', (tester) async {
      await _pump(tester, LegalDocument.accessibilityStatement);

      expect(find.textContaining('not compliant'), findsWidgets);
    });

    testWidgets('should show the last update date in the reader language', (
      tester,
    ) async {
      await _pump(
        tester,
        LegalDocument.privacyPolicy,
        locale: const Locale('fr'),
      );

      expect(find.text('Politique de confidentialité'), findsOneWidget);
      expect(find.textContaining('30 décembre 2026'), findsOneWidget);
    });

    testWidgets('should list every kind of data kept on the device', (
      tester,
    ) async {
      await _pump(tester, LegalDocument.privacyPolicy);

      expect(find.text('What stays on your device'), findsOneWidget);
      for (final kept in [
        'recent searches',
        'album and artist pages',
        'where playback stopped',
        'liked songs',
        'playlists you opened',
        'audio quality',
      ]) {
        expect(find.textContaining(kept), findsWidgets, reason: kept);
      }
    });

    testWidgets('should name what goes to Google without the account', (
      tester,
    ) async {
      await _pump(tester, LegalDocument.privacyPolicy);

      expect(find.textContaining('YouTube Data API'), findsWidgets);
      expect(find.textContaining('without your account'), findsWidgets);
    });

    testWidgets('should close the page from the back button', (tester) async {
      var closed = 0;
      await _pump(tester, LegalDocument.legalNotice, onClose: () => closed++);

      await tester.tap(find.byTooltip('Back'));

      expect(closed, 1);
    });
  });
}
