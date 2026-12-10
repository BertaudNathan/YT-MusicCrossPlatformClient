import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/home/presentation/home_page.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Déconnexions demandées : `true` quand l'effacement des données est coché.
final class _SignOuts {
  final asked = <bool>[];

  void call({required bool eraseLocalData}) => asked.add(eraseLocalData);
}

Future<_SignOuts> _pump(
  WidgetTester tester, {
  int? size = 12500000,
  Locale locale = const Locale('en'),
}) async {
  final signOuts = _SignOuts();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: HomePage(onSignOut: signOuts.call, localDataSize: () async => size),
    ),
  );
  return signOuts;
}

Future<void> _askToSignOut(
  WidgetTester tester, [
  String label = 'Sign out',
]) async {
  await tester.tap(find.byTooltip(label));
  await tester.pumpAndSettle();
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
  await tester.pumpAndSettle();
}

const _erase = 'Also delete my data from this device';

void main() {
  group('HomePage sign-out', () {
    testWidgets('should ask for confirmation before signing out', (
      tester,
    ) async {
      final signOuts = await _pump(tester);

      await _askToSignOut(tester);

      expect(find.text('Sign out?'), findsOneWidget);
      expect(signOuts.asked, isEmpty);
    });

    testWidgets('should keep the local data unless asked', (tester) async {
      final signOuts = await _pump(tester);
      await _askToSignOut(tester);

      await _confirm(tester);

      expect(signOuts.asked, [false]);
    });

    testWidgets('should offer to delete the data, showing their size', (
      tester,
    ) async {
      final signOuts = await _pump(tester);
      await _askToSignOut(tester);

      expect(find.textContaining('12.5 MB used.'), findsOneWidget);
      await tester.tap(find.text(_erase));
      await tester.pump();
      await _confirm(tester);

      expect(signOuts.asked, [true]);
    });

    testWidgets('should not offer to delete data where none is kept', (
      tester,
    ) async {
      final signOuts = await _pump(tester, size: null);
      await _askToSignOut(tester);

      expect(find.text(_erase), findsNothing);
      await _confirm(tester);

      expect(signOuts.asked, [false]);
    });

    testWidgets('should stay signed in when cancelled', (tester) async {
      final signOuts = await _pump(tester);
      await _askToSignOut(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(signOuts.asked, isEmpty);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('should speak French to a French reader', (tester) async {
      await _pump(tester, locale: const Locale('fr'));

      await _askToSignOut(tester, 'Se déconnecter');

      expect(find.text('Se déconnecter ?'), findsOneWidget);
      expect(
        find.text('Supprimer aussi mes données de cet appareil'),
        findsOneWidget,
      );
      expect(find.textContaining('12,5 Mo occupés.'), findsOneWidget);
      expect(find.text('Annuler'), findsOneWidget);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await _askToSignOut(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
