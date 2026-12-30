import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_export_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_settings_section.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';

final _page = Scaffold(
  body: ListView(children: [ListeningSettingsSection(onOpenHistory: () {})]),
);

const _export = 'Export my listening data';

Future<void> _choose(WidgetTester tester, String format) async {
  await tester.tap(find.text(_export));
  await tester.pumpAndSettle();
  await tester.tap(find.text(format));
  await tester.pumpAndSettle();
}

void main() {
  for (final (format, name) in [
    ('Everything (JSON)', r'^listening-history-.*\.json$'),
    ('History (CSV)', r'^listening-history-.*\.csv$'),
    ('Statistics (CSV)', r'^listening-stats-.*\.csv$'),
  ]) {
    testWidgets('should export: $format', (tester) async {
      final l = ListeningWidget(FakeListeningConsentStore(true));
      await l.pump(tester, _page);

      await _choose(tester, format);

      expect(l.saver.saved.single.name, matches(name));
      expect(utf8.decode(l.saver.saved.single.bytes), contains('Get Lucky'));
      expect(l.saver.titles, [_export]);
      expect(find.text('File saved'), findsOneWidget);
    });
  }

  testWidgets('should export even once the recording is off', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(false));
    await l.pump(tester, _page);

    await _choose(tester, 'Everything (JSON)');

    expect(l.saver.saved, hasLength(1));
  });

  testWidgets('should warn that the file is not encrypted', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);

    await tester.tap(find.text(_export));
    await tester.pumpAndSettle();
    expect(find.textContaining("isn't encrypted"), findsOneWidget);
    await expectAccessible(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(l.saver.saved, isEmpty);
  });

  testWidgets('should say so when there is nothing to export', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true), events: []);
    await l.pump(tester, _page);

    await _choose(tester, 'History (CSV)');

    expect(find.textContaining('nothing to export'), findsOneWidget);
    expect(l.saver.saved, isEmpty);
  });

  testWidgets('should say so when the file is not saved', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);
    l.saver.broken = true;

    await _choose(tester, 'Everything (JSON)');

    expect(find.textContaining("couldn't be saved"), findsOneWidget);
  });

  testWidgets('should stay quiet when the user gives up', (tester) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);
    l.saver.answer = false;

    await _choose(tester, 'Everything (JSON)');

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('should fit a text twice as large', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(
      tester,
      _page,
      theme: AppTheme.dark(),
      locale: const Locale('fr'),
    );

    await tapVisible(tester, "Exporter mes données d'écoute");
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tapVisible(tester, 'Statistiques (CSV)');
    await tester.pumpAndSettle();

    expect(utf8.decode(l.saver.saved.single.bytes), contains('year;type;rank'));
  });

  testWidgets('should follow the region, not the language of the app', (
    tester,
  ) async {
    final l = ListeningWidget(FakeListeningConsentStore(true));
    await l.pump(tester, _page);

    await _choose(tester, 'Statistics (CSV)');

    expect(utf8.decode(l.saver.saved.single.bytes), contains('year;type;rank'));
  });

  test('should separate cells as spreadsheets of the region do', () {
    for (final region in ['en-US', 'en_GB.UTF-8', 'C', 'POSIX', '']) {
      expect(csvSeparatorOf(region), ',', reason: region);
    }
    for (final region in ['fr-FR', 'fr_FR.UTF-8', 'fr-BE', 'de_DE@euro']) {
      expect(csvSeparatorOf(region), ';', reason: region);
    }
  });
}
