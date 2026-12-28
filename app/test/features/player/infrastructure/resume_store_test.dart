import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_resume_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_resume_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/resume_point_json.dart';

import '../player_fakes.dart';

final QueuedTrack _full = QueuedTrack(
  id: trackOf('full').id,
  title: 'Get Lucky',
  artists: [
    Credit(
      'Daft Punk',
      pageId: 'UCRr1xG_2WIDs18a6cIiCxeA',
      artwork: ArtworkUrl.parse('https://lh3.googleusercontent.com/daft=w1080'),
    ),
    const Credit('Pharrell Williams'),
  ],
  album: const Credit('Random Access Memories', pageId: 'MPREb_K8qWMWVqXGi'),
  artwork: Uri.parse('https://i.ytimg.com/vi/x/hq.jpg'),
  duration: const Duration(minutes: 4, seconds: 8),
);

ResumePoint _point() => ResumePoint(
  queue: PlaybackQueue.startingAt([
    trackOf('one'),
    _full,
    trackOf('three'),
  ], 1)!.shuffle(Random(1)).withRepeat(PlaybackRepeat.one),
  position: const Duration(seconds: 83),
);

void _contract(Future<ResumeStore> Function() open) {
  test('should have nothing to resume at first', () async {
    expect(await (await open()).load(), isNull);
  });

  test('should give back the last point saved', () async {
    final store = await open();
    final saved = _point();

    await store.save(ResumePoint(queue: saved.queue, position: Duration.zero));
    await store.save(saved);
    final loaded = (await store.load())!;

    expect(loaded.position, const Duration(seconds: 83));
    expect(loaded.queue.index, saved.queue.index);
    expect(loaded.queue.repeat, PlaybackRepeat.one);
    expect(loaded.queue.entries.map((e) => e.key), [
      for (final e in saved.queue.entries) e.key,
    ]);
    expect(loaded.queue.unshuffle().entries.map((e) => e.key), [0, 1, 2]);
    final track = loaded.queue.current;
    expect(track.id, _full.id);
    expect(track.title, 'Get Lucky');
    expect(track.artists, _full.artists);
    expect(track.album, _full.album);
    expect(track.artwork, _full.artwork);
    expect(track.duration, _full.duration);
  });
}

Future<SpaceDatabase> _db() async {
  final db = SpaceDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

Future<ResumePoint?> _loadRaw(Object? json) async {
  final db = await _db();
  await db.saveSetting(DriftResumeStore.settingName, jsonEncode(json));
  return await DriftResumeStore(db).load();
}

Map<String, Object?> _savedJson() => resumePointToJson(_point());

void main() {
  group('MemoryResumeStore', () {
    _contract(() async => MemoryResumeStore());
  });

  group('DriftResumeStore', () {
    _contract(() async => DriftResumeStore(await _db()));

    test('should still know after the app is reopened', () async {
      final dir = await Directory.systemTemp.createTemp('resume');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/space.sqlite');
      final first = SpaceDatabase(NativeDatabase(file));
      await DriftResumeStore(first).save(_point());
      await first.close();

      final reopened = SpaceDatabase(NativeDatabase(file));
      addTearDown(reopened.close);

      final loaded = await DriftResumeStore(reopened).load();
      expect(loaded?.position, const Duration(seconds: 83));
    });

    test('should forget a point that is not JSON', () async {
      final db = await _db();
      await db.saveSetting(DriftResumeStore.settingName, '{oops');

      expect(await DriftResumeStore(db).load(), isNull);
    });

    test('should forget a point of an unknown version', () async {
      final json = _savedJson();

      expect(await _loadRaw({...json, 'version': 99}), isNull);
    });

    test('should forget a point with an invalid track id', () async {
      final json = _savedJson();
      final entries = json['entries']! as List<Object?>;
      final first = entries.first! as Map<String, Object?>;
      final broken = [
        {...first, 'id': '../x'},
        ...entries.skip(1),
      ];

      expect(await _loadRaw({...json, 'entries': broken}), isNull);
    });

    test('should forget a point with a wrong shape', () async {
      expect(await _loadRaw({'version': 1, 'entries': 'x'}), isNull);
    });

    test('should forget a point that is not an object', () async {
      expect(await _loadRaw([1, 2]), isNull);
    });

    test('should forget a point with a negative position', () async {
      final json = _savedJson();

      expect(await _loadRaw({...json, 'positionMs': -1}), isNull);
    });

    test('should read a point saved with artist names only', () async {
      final json = _savedJson();
      final entries = [
        for (final e in json['entries']! as List<Object?>)
          {
            ...e! as Map<String, Object?>,
            'artists': ['Daft Punk', 'Pharrell Williams'],
          }..remove('album'),
      ];

      final track = (await _loadRaw({...json, 'entries': entries}))!
          .queue
          .current;

      expect(track.artists, const [
        Credit('Daft Punk'),
        Credit('Pharrell Williams'),
      ]);
      expect(track.album, isNull);
    });

    test('should drop an artwork not served by Google', () async {
      final json = _savedJson();
      final entries = [
        for (final e in json['entries']! as List<Object?>)
          {...e! as Map<String, Object?>, 'artwork': 'https://evil.test/a.png'},
      ];

      final loaded = await _loadRaw({...json, 'entries': entries});

      expect(loaded?.queue.current.artwork, isNull);
      expect(loaded?.queue.current.title, 'Get Lucky');
    });
  });
}
