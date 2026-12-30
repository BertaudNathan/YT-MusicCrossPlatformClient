import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_settings_section.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';

final int _year = DateTime.now().year;

final _page = Scaffold(
  body: ListView(children: [ListeningSettingsSection(onOpenHistory: () {})]),
);

const _onlyThisYear = 'This year only';
const _fiveYears = 'This year and the four before';

List<ListeningEvent> _twoYears() => [
  for (final (number, year) in [_year - 1, _year].indexed)
    listeningOf(number, startedAt: DateTime.utc(year, 6)),
];

ListeningWidget _section({bool closed = false}) => ListeningWidget(
  FakeListeningConsentStore(true),
  events: _twoYears(),
  closed: closed,
);

ListeningRetention? _shown(WidgetTester tester) => tester
    .widget<RadioGroup<ListeningRetention>>(
      find.byType(RadioGroup<ListeningRetention>),
    )
    .groupValue;

Future<void> _choose(WidgetTester tester, String label) async {
  await tapVisible(tester, label);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should keep less once confirmed', (tester) async {
    final l = _section();
    await l.pump(tester, _page);
    expect(_shown(tester), ListeningRetention.twoYears);

    await _choose(tester, _onlyThisYear);
    expect(find.textContaining('before $_year will'), findsOneWidget);
    expect(l.retention?.kept, ListeningRetention.twoYears);
    await expectAccessible(tester);
    await _choose(tester, 'Delete');

    expect(_shown(tester), ListeningRetention.oneYear);
    expect(l.retention?.kept, ListeningRetention.oneYear);
    expect(await l.store.years(), [_year]);
  });

  testWidgets('should change nothing when cancelled', (tester) async {
    final l = _section();
    await l.pump(tester, _page);

    await _choose(tester, _onlyThisYear);
    await _choose(tester, 'Cancel');

    expect(_shown(tester), ListeningRetention.twoYears);
    expect(await l.store.years(), [_year, _year - 1]);
  });

  testWidgets('should keep more without a question', (tester) async {
    final l = _section();
    await l.pump(tester, _page);

    await _choose(tester, _fiveYears);

    expect(find.byType(AlertDialog), findsNothing);
    expect(l.retention?.kept, ListeningRetention.fiveYears);
    expect(await l.store.years(), [_year, _year - 1]);
  });

  testWidgets('should tell when the choice is not saved', (tester) async {
    final l = _section();
    await l.pump(tester, _page);
    l.retention?.broken = true;

    await _choose(tester, _fiveYears);

    expect(find.textContaining("couldn't be saved"), findsOneWidget);
    expect(_shown(tester), ListeningRetention.twoYears);
  });

  testWidgets('should tell when the older listens remain', (tester) async {
    await _section(closed: true).pump(tester, _page);

    await _choose(tester, _onlyThisYear);
    await _choose(tester, 'Delete');

    expect(find.textContaining("couldn't be deleted yet"), findsOneWidget);
    expect(_shown(tester), ListeningRetention.oneYear);
  });

  testWidgets('should offer no duration it could not read', (tester) async {
    final l = _section()..retention?.broken = true;
    await l.pump(tester, _page);

    expect(find.byType(RadioGroup<ListeningRetention>), findsNothing);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name', (tester) async {
      await _section().pump(tester, _page, theme: theme);
      await tester.ensureVisible(find.text(_fiveYears));
      await tester.pumpAndSettle();

      await expectAccessible(tester);
    });
  }
}
