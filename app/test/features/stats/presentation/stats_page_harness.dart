import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_page.dart';

import '../stats_fakes.dart';
import 'listening_widgets_harness.dart';

/// Année en cours sur l'appareil de test.
final int thisYear = DateTime.now().year;

/// Écoute de test, cette année par défaut.
ListeningEvent heardOf(
  int number, {
  Duration listened = const Duration(minutes: 3),
  bool qualified = true,
  List<Credit>? artists,
  int? year,
}) {
  final event = listeningOf(number, startedAt: DateTime.utc(year ?? thisYear));
  return ListeningEvent(
    id: event.id,
    track: ListenedTrack(
      id: event.track.id,
      title: event.track.title,
      artists: artists ?? event.track.artists,
    ),
    startedAt: event.startedAt,
    utcOffset: event.utcOffset,
    listened: listened,
    qualified: qualified,
  );
}

/// Page des statistiques, avec les écoutes et le choix du test.
final class StatsPageHarness {
  new({
    bool? allowed = true,
    List<ListeningEvent>? events,
    bool space = true,
    bool opening = false,
    DateTime? now,
  }) : listening = ListeningWidget(
         space ? FakeListeningConsentStore(allowed) : null,
         events: events,
         opening: opening,
         now: now,
       );

  final ListeningWidget listening;
  final openedArtists = <String>[];
  final openedRetrospectives = <int>[];
  int settings = 0;

  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) => listening.pump(
    tester,
    StatsPage(
      onOpenArtist: openedArtists.add,
      onOpenRetrospective: openedRetrospectives.add,
      onOpenSettings: () => settings++,
    ),
    theme: theme,
    locale: locale,
  );
}
