import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/offline/presentation/pending_changes_page.dart';

import 'pending_changes_harness.dart';

void main() {
  testWidgets('should say everything is synced without changes', (
    tester,
  ) async {
    await PendingChangesHarness().pump(tester, const PendingChangesPage());

    expect(find.text('Everything is synced.'), findsOneWidget);
  });

  testWidgets('should list the waiting changes and why they wait', (
    tester,
  ) async {
    final page = PendingChangesHarness();
    await page.add('Get Lucky');
    await page.add('Around the World', failed: true);
    await page.pump(tester, const PendingChangesPage());

    await page.tell(tester, ConnectivityStatus.offline);

    expect(find.text('Like “Get Lucky”'), findsOneWidget);
    expect(find.text('Waiting to be sent'), findsOneWidget);
    expect(find.text('Like “Around the World”'), findsOneWidget);
    expect(find.text('Refused by your account: not synced'), findsOneWidget);
    expect(find.textContaining('1 change could not be synced'), findsOneWidget);
    expect(
      find.textContaining("You're offline. They will be sent"),
      findsOneWidget,
    );
  });

  testWidgets('should tell when a change will be tried again', (tester) async {
    final page = PendingChangesHarness();
    final change = await page.add('Get Lucky');
    await page.outbox.postpone(
      change.id,
      until: DateTime(2026, 12, 17, 14, 32),
    );
    await page.pump(tester, const PendingChangesPage());

    expect(find.text('Next try at 14:32'), findsOneWidget);
  });

  testWidgets('should send a refused change again', (tester) async {
    final page = PendingChangesHarness();
    await page.add('Get Lucky', failed: true);
    await page.pump(tester, const PendingChangesPage());

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(page.sender.targets, ['Get Lucky']);
    expect(find.text('Everything is synced.'), findsOneWidget);
  });

  testWidgets('should forget a refused change and sync the library', (
    tester,
  ) async {
    final page = PendingChangesHarness();
    await page.add('Get Lucky', failed: true);
    await page.pump(tester, const PendingChangesPage());

    await tester.tap(find.text('Forget'));
    await tester.pumpAndSettle();

    expect(find.text('Everything is synced.'), findsOneWidget);
    expect(page.library.syncs, 1);
    expect(
      find.text('Change forgotten. Your account keeps its version.'),
      findsOneWidget,
    );
    expect(page.sender.targets, isEmpty);
  });

  testWidgets('should speak French', (tester) async {
    final page = PendingChangesHarness();
    await page.add('Get Lucky', failed: true);
    await page.pump(
      tester,
      const PendingChangesPage(),
      locale: const Locale('fr'),
    );

    expect(find.text('Modifications à synchroniser'), findsOneWidget);
    expect(find.text('Aimer « Get Lucky »'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in the $name theme, at 200 %', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final page = PendingChangesHarness();
      await page.add('Get Lucky');
      await page.add('Around the World', failed: true);
      await page.pump(tester, const PendingChangesPage(), theme: theme);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }
}
