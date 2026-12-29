import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/stats_artworks.dart';
import 'package:ytmusic_client/features/stats/presentation/retrospective_page.dart';

import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';
import 'stats_page_harness.dart';

/// Page de la rétrospective, un 15 décembre par défaut.
final class RetrospectiveHarness {
  new({
    List<ListeningEvent>? events,
    bool? allowed = true,
    DateTime? now,
    bool opening = false,
    StatsArtworkFinder? finder,
    this.year,
  }) : listening = ListeningWidget(
         FakeListeningConsentStore(allowed),
         events: events ?? [heardOf(1)],
         now: now ?? DateTime.utc(thisYear, 12, 15),
         opening: opening,
         finder: finder,
       );

  final ListeningWidget listening;
  final int? year;
  int statsOpened = 0;

  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) => listening.pump(
    tester,
    RetrospectivePage(year: year ?? thisYear, onOpenStats: () => statsOpened++),
    theme: theme,
    locale: locale,
  );
}

/// Passe à la carte suivante.
Future<void> nextCard(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Next card'));
  await tester.pumpAndSettle();
}
