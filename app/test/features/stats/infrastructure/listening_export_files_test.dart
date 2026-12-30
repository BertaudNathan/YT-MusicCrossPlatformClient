import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_export.dart';
import 'package:ytmusic_client/features/stats/domain/yearly_stats.dart';
import 'package:ytmusic_client/features/stats/infrastructure/listening_export_files.dart';

import '../stats_fakes.dart';

const _url = 'https://music.youtube.com';

const _header =
    'date,time,timeZone,title,artists,listenedSeconds,counted,url,eventId';

ListeningEvent _listen({
  String title = 'Get Lucky',
  List<Credit>? artists,
  Duration utcOffset = const Duration(hours: 5, minutes: 30),
}) {
  final event = listeningOf(
    1,
    startedAt: DateTime.utc(2026, 7, 14, 22, 5, 3, 120),
    utcOffset: utcOffset,
    listened: const Duration(milliseconds: 187250),
  );
  return ListeningEvent(
    id: event.id,
    track: ListenedTrack(
      id: event.track.id,
      title: title,
      artists: artists ?? event.track.artists,
    ),
    startedAt: event.startedAt,
    utcOffset: event.utcOffset,
    listened: event.listened,
    qualified: event.qualified,
  );
}

ExportFile _encode(
  ListeningEvent event,
  ListeningExportFormat format, {
  String separator = ',',
}) => ListeningExportFiles(separator: separator).encode(
  ListeningExport(
    exportedAt: DateTime.utc(2026, 12, 30, 9),
    events: [event],
    years: [
      const YearlyStatsCalculator()(2026, [event]),
    ],
  ),
  format,
);

String _text(ExportFile file) => utf8.decode(file.bytes);

/// Lignes du CSV, sans la marque d'encodage du début.
List<String> _lines(ExportFile file) {
  expect(file.bytes.take(3), [0xEF, 0xBB, 0xBF]);
  return _text(file).replaceFirst('\u{FEFF}', '').split('\r\n');
}

void main() {
  test('should write everything in the JSON', () {
    final file = _encode(_listen(), ListeningExportFormat.json);

    expect(file.name, 'listening-history-2026-12-30.json');
    expect(file.mimeType, 'application/json');
    expect(jsonDecode(_text(file)), {
      'format': 'listening-export',
      'version': 1,
      'exportedAt': '2026-12-30T09:00:00.000Z',
      'listens': [
        {
          'eventId': eventIdOf(1).value,
          'videoId': '5NV6Rdv1a3I',
          'title': 'Get Lucky',
          'artists': [
            {'name': 'Daft Punk', 'pageId': 'UCRr1xG_2WIDs18a6cIiCxeA'},
          ],
          'startedAt': '2026-07-15T03:35:03.120+05:30',
          'listenedMs': 187250,
          'counted': true,
        },
      ],
      'years': [
        {
          'year': 2026,
          'since': '2026-07-15T03:35:03.120',
          'minutes': 3,
          'topArtists': [
            {
              'name': 'Daft Punk',
              'pageId': 'UCRr1xG_2WIDs18a6cIiCxeA',
              'listenedMs': 187250,
            },
          ],
          'topTracks': [
            {
              'videoId': '5NV6Rdv1a3I',
              'title': 'Get Lucky',
              'artists': [
                {'name': 'Daft Punk', 'pageId': 'UCRr1xG_2WIDs18a6cIiCxeA'},
              ],
              'plays': 1,
            },
          ],
        },
      ],
    });
  });

  test('should write one line per listen, in local time', () {
    final file = _encode(_listen(), ListeningExportFormat.listensCsv);

    expect(file.name, 'listening-history-2026-12-30.csv');
    expect(file.mimeType, 'text/csv');
    expect(_lines(file), [
      _header,
      [
        ...['2026-07-15', '03:35:03', 'UTC+05:30', 'Get Lucky', 'Daft Punk'],
        ...['187', 'true', '$_url/watch?v=5NV6Rdv1a3I', eventIdOf(1).value],
      ].join(','),
      '',
    ]);
  });

  test('should write a time zone west of Greenwich', () {
    final event = _listen(utcOffset: const Duration(hours: -3, minutes: -30));

    expect(
      _text(_encode(event, ListeningExportFormat.json)),
      contains('T18:35:03.120-03:30'),
    );
    expect(
      _lines(_encode(event, ListeningExportFormat.listensCsv))[1],
      startsWith('2026-07-14,18:35:03,UTC-03:30,'),
    );
  });

  test('should write the totals and rankings of each year', () {
    final file = _encode(_listen(), ListeningExportFormat.statsCsv);

    expect(file.name, 'listening-stats-2026-12-30.csv');
    expect(_lines(file), [
      'year,type,rank,name,artists,listenedMinutes,plays,url',
      '2026,total,,,,3,,',
      '2026,artist,1,Daft Punk,,3,,$_url/channel/UCRr1xG_2WIDs18a6cIiCxeA',
      '2026,track,1,Get Lucky,Daft Punk,,1,$_url/watch?v=5NV6Rdv1a3I',
      '',
    ]);
  });

  test('should quote what would break the table', () {
    final event = _listen(
      title: 'Say "hi", you\nand me',
      artists: const [Credit('A'), Credit('B')],
    );

    expect(
      _text(_encode(event, ListeningExportFormat.listensCsv)),
      contains(',"Say ""hi"", you\nand me","A, B",'),
    );
  });

  test('should leave an ordinary title alone', () {
    for (final title in ['One More Time - Live', 'A=B', '50+50', 'me@home']) {
      expect(
        _text(_encode(_listen(title: title), ListeningExportFormat.listensCsv)),
        contains(',$title,'),
      );
    }
  });

  test('should not let the second artist be a formula', () {
    final event = _listen(artists: const [Credit('A'), Credit('=1')]);

    expect(
      _text(_encode(event, ListeningExportFormat.listensCsv, separator: ';')),
      contains(";A, '=1;"),
    );
  });

  test('should follow the separator of the spreadsheet', () {
    final file = _encode(
      _listen(title: 'One; two, three'),
      ListeningExportFormat.listensCsv,
      separator: ';',
    );

    expect(_lines(file).first, _header.replaceAll(',', ';'));
    expect(_lines(file)[1], contains(';"One; two, three";Daft Punk;'));
  });

  // Un titre vient de YouTube : un tableur ne doit pas l'exécuter, même s'il
  // attend un autre séparateur que celui du fichier.
  for (final (title, safe) in [
    ('=1+1', "'=1+1"),
    ('+1', "'+1"),
    ('-1', "'-1"),
    ('@SUM(A1)', "'@SUM(A1)"),
    (' =1', " '=1"),
    ('\t=1', "\t'=1"),
    ('\r=1', "\r'=1"),
    ('x;=1', "x;'=1"),
    ('x, =1', "x, '=1"),
    ('x\n=1', "x\n'=1"),
    ('x;"=1"', 'x;""\'=1""'),
  ]) {
    test('should not let a title be a formula: ${jsonEncode(title)}', () {
      final event = _listen(title: title);

      for (final separator in [',', ';']) {
        final file = _encode(
          event,
          ListeningExportFormat.listensCsv,
          separator: separator,
        );
        expect(_text(file), contains(safe));
      }
      expect(
        _text(_encode(event, ListeningExportFormat.json)),
        contains('"title": ${jsonEncode(title)}'),
      );
    });
  }
}
