import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';

/// Artiste du classement de l'année et temps passé à l'écouter.
@immutable
final class RankedArtist {
  const new({
    required this.artist,
    required this.listened,
    required this.mostHeard,
  });

  final Credit artist;
  final Duration listened;

  /// Son titre écouté le plus longtemps dans l'année.
  final ListenedTrack mostHeard;
}

/// Titre du classement de l'année et nombre d'écoutes qui comptent.
@immutable
final class RankedTrack {
  const new({required this.track, required this.plays});

  final ListenedTrack track;
  final int plays;
}

/// Statistiques d'une année civile (US-STATS-03), calculées sur l'appareil.
@immutable
final class YearlyStats {
  const new({
    required this.year,
    required this.minutes,
    required this.topArtists,
    required this.topTracks,
    required this.since,
  });

  final int year;

  /// Minutes entières écoutées, toutes écoutes comprises.
  final int minutes;

  /// Cinq artistes au plus, du plus écouté au moins écouté.
  final List<RankedArtist> topArtists;

  /// Cinq titres au plus, du plus écouté au moins écouté.
  final List<RankedTrack> topTracks;

  /// Heure locale de la première écoute connue ; `null` sans écoute.
  final DateTime? since;

  /// Aucune écoute cette année-là.
  bool get isEmpty => since == null;
}

/// Calcul de référence des statistiques d'une année (stats.md).
final class YearlyStatsCalculator {
  const new();

  /// Longueur des classements.
  static const top = 5;

  /// Statistiques de [year] d'après [events], dans n'importe quel ordre.
  YearlyStats call(int year, Iterable<ListeningEvent> events) {
    final heard = [
      for (final event in events)
        if (event.year == year) event,
    ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final total = heard.fold(Duration.zero, (sum, e) => sum + e.listened);
    final first = heard.firstOrNull;
    return YearlyStats(
      year: year,
      minutes: total.inMinutes,
      topArtists: _artists(heard),
      topTracks: _tracks(heard),
      since: first?.startedAt.add(first.utcOffset),
    );
  }

  static List<RankedTrack> _tracks(List<ListeningEvent> heard) {
    final tallies = <String, _Tally<ListenedTrack>>{};
    for (final event in heard) {
      (tallies[event.track.id.value] ??= _Tally(event.track))
        ..subject = event.track
        ..add(event);
    }
    final ranked = tallies.values.where((tally) => tally.plays > 0).toList()
      ..sort(_byPlays);
    return [
      for (final tally in ranked.take(top))
        RankedTrack(track: tally.subject, plays: tally.plays),
    ];
  }

  static List<RankedArtist> _artists(List<ListeningEvent> heard) {
    final pages = _pagesByName(heard);
    final tallies = <String, _Tally<Credit>>{};
    for (final event in heard) {
      // Crédité deux fois sur un titre, un artiste n'y compte qu'une fois.
      final credited = {
        for (final artist in event.track.artists) _keyOf(artist, pages): artist,
      };
      for (final MapEntry(:key, value: artist) in credited.entries) {
        final tally = tallies[key] ??= _Tally(artist);
        // Le nom le plus récent, sans perdre la page.
        if (artist.pageId != null) tally.subject = artist;
        tally.add(event);
      }
    }
    final ranked = tallies.values.toList()..sort(_byTime);
    return [
      for (final tally in ranked.take(top))
        RankedArtist(
          artist: tally.subject,
          listened: tally.listened,
          mostHeard: tally.mostHeard,
        ),
    ];
  }

  /// Pages connues de chaque nom : un titre peut créditer un artiste sans sa
  /// page (ADR 0027).
  static Map<String, Set<String>> _pagesByName(List<ListeningEvent> heard) {
    final pages = <String, Set<String>>{};
    for (final event in heard) {
      for (final Credit(:name, :pageId) in event.track.artists) {
        if (pageId != null) (pages[name.toLowerCase()] ??= {}).add(pageId);
      }
    }
    return pages;
  }

  /// La page de l'artiste ou, sans elle, la seule page connue sous son nom.
  /// Deux homonymes ne sont jamais confondus.
  static String _keyOf(Credit artist, Map<String, Set<String>> pages) {
    if (artist.pageId case final id?) return 'page:$id';
    final name = artist.name.toLowerCase();
    final page = pages[name]?.singleOrNull;
    return page == null ? 'name:$name' : 'page:$page';
  }

  static int _byPlays(_Tally<Object> a, _Tally<Object> b) => _firstDifference([
    b.plays.compareTo(a.plays),
    b.listened.compareTo(a.listened),
    b.last.compareTo(a.last),
  ]);

  static int _byTime(_Tally<Object> a, _Tally<Object> b) => _firstDifference([
    b.listened.compareTo(a.listened),
    b.plays.compareTo(a.plays),
    b.last.compareTo(a.last),
  ]);

  static int _firstDifference(List<int> comparisons) =>
      comparisons.firstWhere((order) => order != 0, orElse: () => 0);
}

/// Écoutes cumulées d'un titre ou d'un artiste, ajoutées dans l'ordre.
final class _Tally<T> {
  new(this.subject);

  T subject;
  int plays = 0;
  Duration listened = Duration.zero;
  DateTime last = DateTime.utc(0);
  final _tracks = <String, (ListenedTrack, Duration)>{};

  /// Titre écouté le plus longtemps ; à égalité, le premier entendu.
  ListenedTrack get mostHeard =>
      _tracks.values.reduce((a, b) => b.$2 > a.$2 ? b : a).$1;

  void add(ListeningEvent event) {
    if (event.qualified) plays++;
    listened += event.listened;
    last = event.startedAt;
    final ListeningEvent(:track, listened: time) = event;
    final heard = _tracks[track.id.value]?.$2 ?? Duration.zero;
    _tracks[track.id.value] = (track, heard + time);
  }
}
