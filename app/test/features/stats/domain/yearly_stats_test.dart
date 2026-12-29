import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';

import '../stats_fakes.dart';

int _count = 0;

/// Écoute de [title] par [artists] pendant [seconds], le [day] janvier 2026.
ListeningEvent _heard(
  String title, {
  List<Credit> artists = const [Credit('Air', pageId: 'UCair')],
  int seconds = 60,
  int day = 1,
}) => ListeningEvent(
  id: eventIdOf(++_count),
  track: ListenedTrack(
    id: ListenedTrackId.create(title.padRight(11, '_'))
        .fold((id) => id, (f) => throw StateError(f.code)),
    title: title,
    artists: artists,
  ),
  startedAt: DateTime.utc(2026, 1, day, 12),
  utcOffset: const Duration(hours: 1),
  listened: Duration(seconds: seconds),
  qualified: seconds >= 30,
);

YearlyStats _statsOf(List<ListeningEvent> events) =>
    const YearlyStatsCalculator()(2026, events);

List<String> _tracks(YearlyStats stats) => [
  for (final track in stats.topTracks) track.track.title,
];

List<String> _artists(YearlyStats stats) => [
  for (final artist in stats.topArtists) artist.artist.name,
];

void main() {
  _totalTests();
  _trackTests();
  _artistTests();
  _mostHeardTests();
}

void _totalTests() => group('Total', () {
  test('should add every listen, then round the minutes down', () {
    final stats = _statsOf([
      _heard('a', seconds: 100),
      _heard('b', seconds: 10),
      _heard('c', seconds: 69),
    ]);

    expect(stats.minutes, 2);
  });

  test('should say since when it knows, in local time', () {
    final late = ListeningEvent(
      id: eventIdOf(9000),
      track: _heard('a').track,
      startedAt: DateTime.utc(2026, 3, 11, 23, 30),
      utcOffset: const Duration(hours: 1),
      listened: const Duration(minutes: 1),
      qualified: true,
    );
    final later = listeningOf(9001, startedAt: DateTime.utc(2026, 5));

    expect(_statsOf([later, late]).since, DateTime.utc(2026, 3, 12, 0, 30));
  });

  test('should leave the other years out', () {
    final stats = _statsOf([
      listeningOf(9002, startedAt: DateTime.utc(2025, 12, 31, 23)),
      _heard('a'),
    ]);

    expect(stats.minutes, 1);
    expect(_tracks(stats), ['a']);
  });

  test('should be empty without a listen', () {
    final stats = _statsOf(const []);

    expect(stats.isEmpty, isTrue);
    expect((stats.minutes, stats.since), (0, null));
    expect(_statsOf([_heard('a', seconds: 5)]).isEmpty, isFalse);
  });
});

void _trackTests() => group('Top tracks', () {
  test('should rank by qualified plays, five at most', () {
    final stats = _statsOf([
      for (final (index, title) in ['f', 'e', 'd', 'c', 'b', 'a'].indexed)
        for (var i = 0; i <= index; i++) _heard(title),
    ]);

    expect(_tracks(stats), ['a', 'b', 'c', 'd', 'e']);
    expect(stats.topTracks.first.plays, 6);
  });

  test('should not rank a track that was only skipped', () {
    final stats = _statsOf([
      for (var i = 0; i < 9; i++) _heard('skipped', seconds: 29),
      _heard('played', seconds: 30),
    ]);

    expect(_tracks(stats), ['played']);
  });

  test('should break a tie by time, then by the latest listen', () {
    final stats = _statsOf([
      _heard('newest', day: 9),
      _heard('longest', seconds: 90),
      _heard('oldest', day: 2),
    ]);

    expect(_tracks(stats), ['longest', 'newest', 'oldest']);
  });

  test('should show a track as it was last named', () {
    final first = _heard('song');
    final renamed = ListeningEvent(
      id: eventIdOf(9003),
      track: ListenedTrack(
        id: first.track.id,
        title: 'Song (Remastered)',
        artists: first.track.artists,
      ),
      startedAt: DateTime.utc(2026, 6),
      utcOffset: Duration.zero,
      listened: const Duration(minutes: 1),
      qualified: true,
    );

    final [track] = _statsOf([renamed, first]).topTracks;

    expect(track.track.title, 'Song (Remastered)');
    expect(track.plays, 2);
  });
});

void _mostHeardTests() => group('Most heard track of an artist', () {
  test('should be the one listened to for the longest', () {
    final stats = _statsOf([
      _heard('a', seconds: 100),
      _heard('b', day: 2),
      _heard('b', day: 3),
      _heard('c', seconds: 500, artists: const [Credit('M83')]),
    ]);

    expect(
      {for (final a in stats.topArtists) a.artist.name: a.mostHeard.title},
      {'M83': 'c', 'Air': 'b'},
    );
  });
});

void _artistTests() => group('Top artists', () {
  const air = Credit('Air', pageId: 'UCair');
  const beck = Credit('Beck', pageId: 'UCbeck');

  test('should rank by time, skipped tracks included', () {
    final stats = _statsOf([
      _heard('a', seconds: 100),
      for (var i = 0; i < 6; i++)
        _heard('b', artists: const [beck], seconds: 20),
    ]);

    expect(_artists(stats), ['Beck', 'Air']);
    expect(stats.topArtists.first.listened, const Duration(minutes: 2));
  });

  test('should credit the whole time to each artist, once', () {
    final stats = _statsOf([
      _heard('duo', artists: const [air, beck, air], seconds: 100),
    ]);

    expect(stats.topArtists.map((artist) => artist.listened.inSeconds), [
      100,
      100,
    ]);
  });

  test('should break a tie by qualified plays', () {
    final stats = _statsOf([
      for (var i = 0; i < 3; i++) _heard('a', seconds: 20),
      _heard('b', artists: const [beck]),
    ]);

    expect(_artists(stats), ['Beck', 'Air']);
  });

  test('should recognise an artist credited without a page', () {
    final stats = _statsOf([
      _heard('a', artists: const [Credit('AIR')]),
      _heard('b'),
    ]);

    final [artist] = stats.topArtists;
    expect(artist.listened, const Duration(minutes: 2));
    expect(artist.artist.pageId, 'UCair');
  });

  test('should keep two artists of the same name apart', () {
    final stats = _statsOf([
      _heard('a'),
      _heard('b', artists: const [Credit('Air', pageId: 'UCother')]),
      _heard('c', artists: const [Credit('Air')]),
    ]);

    expect(stats.topArtists, hasLength(3));
  });
});
