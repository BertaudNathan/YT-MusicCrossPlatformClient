import 'dart:convert';

import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/infrastructure/csv_table.dart';

const _site = 'https://music.youtube.com';

/// Export en JSON et en CSV (ADR 0037). Les noms de champs sont en anglais et
/// ne changent pas avec la langue : un autre logiciel peut les relire.
final class ListeningExportFiles implements ListeningExportEncoder {
  const new({required this.separator});

  /// Séparateur attendu par les tableurs de l'appareil : « ; » là où la
  /// virgule sert aux décimales.
  final String separator;

  @override
  ExportFile encode(ListeningExport export, ListeningExportFormat format) {
    final day = export.exportedAt.toLocal().toIso8601String().substring(0, 10);
    return switch (format) {
      .json => ExportFile(
        name: 'listening-history-$day.json',
        mimeType: 'application/json',
        bytes: utf8.encode(
          const JsonEncoder.withIndent('  ').convert(_json(export)),
        ),
      ),
      .listensCsv => ExportFile(
        name: 'listening-history-$day.csv',
        mimeType: 'text/csv',
        bytes: csvBytes(_listens(export.events), separator: separator),
      ),
      .statsCsv => ExportFile(
        name: 'listening-stats-$day.csv',
        mimeType: 'text/csv',
        bytes: csvBytes(_stats(export.years), separator: separator),
      ),
    };
  }

  static Map<String, Object?> _json(ListeningExport export) => {
    'format': 'listening-export',
    'version': 1,
    'exportedAt': export.exportedAt.toIso8601String(),
    'listens': [...export.events.map(_listenJson)],
    'years': [...export.years.map(_yearJson)],
  };

  static Map<String, Object?> _listenJson(ListeningEvent event) => {
    'eventId': event.id.value,
    'videoId': event.track.id.value,
    'title': event.track.title,
    'artists': _artistsJson(event.track.artists),
    'startedAt': '${_local(event)}${_offset(event.utcOffset)}',
    'listenedMs': event.listened.inMilliseconds,
    'counted': event.qualified,
  };

  static Map<String, Object?> _yearJson(YearlyStats stats) => {
    'year': stats.year,
    'since': stats.since?.toIso8601String().replaceFirst('Z', ''),
    'minutes': stats.minutes,
    'topArtists': [
      for (final RankedArtist(:artist, :listened) in stats.topArtists)
        {..._artistJson(artist), 'listenedMs': listened.inMilliseconds},
    ],
    'topTracks': [
      for (final RankedTrack(:track, :plays) in stats.topTracks)
        {
          'videoId': track.id.value,
          'title': track.title,
          'artists': _artistsJson(track.artists),
          'plays': plays,
        },
    ],
  };

  static List<Map<String, Object?>> _artistsJson(List<Credit> artists) => [
    ...artists.map(_artistJson),
  ];

  static Map<String, Object?> _artistJson(Credit artist) => {
    'name': artist.name,
    'pageId': artist.pageId,
  };

  static Iterable<List<Object?>> _listens(List<ListeningEvent> events) => [
    const [
      'date',
      'time',
      'timeZone',
      'title',
      'artists',
      'listenedSeconds',
      'counted',
      'url',
      'eventId',
    ],
    for (final event in events)
      [
        _local(event).substring(0, 10),
        _local(event).substring(11, 19),
        'UTC${_offset(event.utcOffset)}',
        event.track.title,
        _names(event.track.artists),
        event.listened.inSeconds,
        event.qualified,
        _trackUrl(event.track),
        event.id.value,
      ],
  ];

  static Iterable<List<Object?>> _stats(List<YearlyStats> years) => [
    const [
      'year',
      'type',
      'rank',
      'name',
      'artists',
      'listenedMinutes',
      'plays',
      'url',
    ],
    for (final stats in years) ..._yearRows(stats),
  ];

  static Iterable<List<Object?>> _yearRows(YearlyStats stats) sync* {
    final year = stats.year;
    yield [year, 'total', null, null, null, stats.minutes, null, null];
    for (final (index, ranked) in stats.topArtists.indexed) {
      final RankedArtist(artist: Credit(:name, :pageId), :listened) = ranked;
      final url = pageId == null ? null : '$_site/channel/$pageId';
      yield [
        ...[year, 'artist', index + 1, name, null],
        ...[listened.inMinutes, null, url],
      ];
    }
    for (final (index, ranked) in stats.topTracks.indexed) {
      final RankedTrack(:track, :plays) = ranked;
      yield [
        ...[year, 'track', index + 1, track.title, _names(track.artists)],
        ...[null, plays, _trackUrl(track)],
      ];
    }
  }

  static String _names(List<Credit> artists) =>
      artists.map((artist) => artist.name).join(', ');

  static String _trackUrl(ListenedTrack track) =>
      '$_site/watch?v=${track.id.value}';

  /// Heure de l'écoute là où elle a eu lieu, sans fuseau.
  static String _local(ListeningEvent event) => event.startedAt
      .toUtc()
      .add(event.utcOffset)
      .toIso8601String()
      .replaceFirst('Z', '');

  static String _offset(Duration offset) {
    final minutes = offset.inMinutes.abs();
    String two(int number) => '$number'.padLeft(2, '0');
    final sign = offset.isNegative ? '-' : '+';
    return '$sign${two(minutes ~/ 60)}:${two(minutes % 60)}';
  }
}
