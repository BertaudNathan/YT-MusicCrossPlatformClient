import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_history_page.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';

const _page = ListeningHistoryPage();
final int _year = DateTime.now().year;

ListeningWidget _history([List<ListeningEvent>? events]) =>
    ListeningWidget(FakeListeningConsentStore(true), events: events);

/// Deux écoutes de cette année, une de l'année d'avant.
List<ListeningEvent> _twoYears() => [
  listeningOf(1, startedAt: DateTime.utc(_year, 3, 2, 8, 5)),
  listeningOf(
    2,
    startedAt: DateTime.utc(_year, 3, 2, 22, 30),
    utcOffset: const Duration(hours: 2),
    listened: const Duration(seconds: 40),
  ),
  listeningOf(3, startedAt: DateTime.utc(_year - 1, 6)),
];

Future<void> _confirm(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
  await tester.pumpAndSettle();
}

void main() {
  _readingTests();
  _erasingTests();
  _statesTests();
}

void _readingTests() => group('ListeningHistoryPage, reading', () {
  testWidgets('should list the listens, latest first, at local time', (
    tester,
  ) async {
    await _history(_twoYears()).pump(tester, _page);

    expect(find.text('Get Lucky'), findsNWidgets(2));
    final latest = find.textContaining('Mar 3, $_year');
    final first = find.textContaining('Mar 2, $_year');
    expect(tester.getTopLeft(latest).dy, lessThan(tester.getTopLeft(first).dy));
    expect(find.textContaining('00:30'), findsOneWidget);
    expect(find.textContaining('Less than a minute'), findsOneWidget);
    expect(find.textContaining('Daft Punk'), findsNWidgets(2));
  });

  testWidgets('should be accessible, even with large text', (tester) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await _history(_twoYears()).pump(tester, _page, theme: theme);
      await expectAccessible(tester);
    }
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
});

void _erasingTests() => group('ListeningHistoryPage, erasing', () {
  testWidgets('should delete one listen once confirmed', (tester) async {
    final l = _history(_twoYears());
    await l.pump(tester, _page);
    final delete = find.byTooltip('Delete this listen').first;

    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await l.kept(), 2);

    await tester.tap(delete);
    await _confirm(tester);

    final [kept] = await l.store.ofYear(_year);
    expect(kept.id, eventIdOf(1));
    expect(find.text('Listen deleted'), findsOneWidget);
    expect(find.text('Get Lucky'), findsOneWidget);
  });

  testWidgets('should delete the chosen year only', (tester) async {
    final l = _history(_twoYears());
    await l.pump(tester, _page);

    await tester.tap(find.text('${_year - 1}'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete the listens of ${_year - 1}'));
    await _confirm(tester);

    expect(await l.store.years(), [_year]);
    expect(find.text('Listens of ${_year - 1} deleted'), findsOneWidget);
    expect(find.text('Get Lucky'), findsNWidgets(2));
  });
});

void _statesTests() => group('ListeningHistoryPage, states', () {
  testWidgets('should have nothing to delete without a listen', (tester) async {
    await _history([]).pump(tester, _page);

    expect(find.text('No listens recorded'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    await expectAccessible(tester);
  });

  testWidgets('should tell when the listens cannot be read', (tester) async {
    await ListeningWidget(null, closed: true).pump(tester, _page);

    expect(find.text("Your listens couldn't be read."), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('should wait for the space of the account', (tester) async {
    await ListeningWidget(null, events: [], opening: true).pump(tester, _page);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('No listens recorded'), findsNothing);
  });
});
