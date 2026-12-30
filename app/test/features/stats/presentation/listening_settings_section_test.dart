import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_settings_section.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';

final _page = Scaffold(
  body: ListView(children: [ListeningSettingsSection(onOpenHistory: () {})]),
);

final Finder _switch = find.byType(SwitchListTile);

void main() {
  testWidgets('should turn the recording on without a question', (
    tester,
  ) async {
    final l = ListeningWidget(FakeListeningConsentStore(false));
    await l.pump(tester, _page);
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);

    await tester.tap(_switch);
    await tester.pumpAndSettle();

    expect(l.state, ListeningConsent.allowed);
    expect(l.consent?.allowed, isTrue);
  });

  testWidgets('should turn it off and keep the history', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);

    await tester.tap(_switch);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();

    expect(l.consent?.allowed, isFalse);
    expect(await l.kept(), 1);
  });

  testWidgets('should erase the history when asked to', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);

    await tester.tap(_switch);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();

    expect(l.consent?.allowed, isFalse);
    expect(await l.kept(), 0);
    expect(find.text('Listening history deleted'), findsOneWidget);
  });

  testWidgets('should still erase the history once turned off', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(false));
    await l.pump(tester, _page);

    await tester.tap(find.text('Delete the recorded history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await l.kept(), 1);
    await tester.tap(find.text('Delete the recorded history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(l.state, ListeningConsent.refused);
    expect(await l.kept(), 0);
    expect(find.text('Listening history deleted'), findsOneWidget);
    await expectAccessible(tester);
  });

  testWidgets('should erase the history and go on recording', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);

    await tester.tap(find.text('Delete the recorded history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(l.state, ListeningConsent.allowed);
    expect(l.consent?.allowed, isTrue);
    expect(await l.kept(), 0);
    expect(find.text('Listening history deleted'), findsOneWidget);
  });

  testWidgets('should tell when the history was not erased', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true), closed: true);
    await l.pump(tester, _page);

    await tester.tap(find.text('Delete the recorded history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('The deletion failed. Try again.'), findsOneWidget);
  });

  testWidgets('should change nothing when cancelled', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);

    await tester.tap(_switch);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(l.state, ListeningConsent.allowed);
    expect(await l.kept(), 1);
  });

  testWidgets('should tell when the choice is not saved', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(false));
    await l.pump(tester, _page);
    l.consent?.broken = true;

    await tester.tap(_switch);
    await tester.pumpAndSettle();

    expect(find.textContaining("couldn't be saved"), findsOneWidget);
  });

  testWidgets('should be absent where nothing is recorded', (tester) async {
    await ListeningWidget(null).pump(tester, _page);

    expect(_switch, findsNothing);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name', (tester) async {
      await ListeningWidget(FakeListeningConsentStore(true))
          .pump(tester, _page, theme: theme);

      await expectAccessible(tester);
    });
  }
}
