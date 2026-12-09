import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/home/presentation/home_page.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester,
  VoidCallback onSignOut, {
  Locale locale = const Locale('en'),
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomePage(onSignOut: onSignOut),
    ),
  );
}

Future<void> _askToSignOut(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Sign out'));
  await tester.pumpAndSettle();
}

void main() {
  group('HomePage sign-out', () {
    testWidgets('should ask for confirmation before signing out', (
      tester,
    ) async {
      var signOuts = 0;
      await _pump(tester, () => signOuts++);

      await _askToSignOut(tester);

      expect(find.text('Sign out?'), findsOneWidget);
      expect(signOuts, 0);
    });

    testWidgets('should sign out once confirmed', (tester) async {
      var signOuts = 0;
      await _pump(tester, () => signOuts++);
      await _askToSignOut(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(signOuts, 1);
    });

    testWidgets('should stay signed in when cancelled', (tester) async {
      var signOuts = 0;
      await _pump(tester, () => signOuts++);
      await _askToSignOut(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(signOuts, 0);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('should speak French to a French reader', (tester) async {
      await _pump(tester, () {}, locale: const Locale('fr'));

      await tester.tap(find.byTooltip('Se déconnecter'));
      await tester.pumpAndSettle();

      expect(find.text('Se déconnecter ?'), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, () {});

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
