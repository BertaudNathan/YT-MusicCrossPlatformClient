import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';
import 'package:ytmusic_client/features/player/infrastructure/stream_preparations.dart';

typedef _Outcome = Result<void, PlaybackFailure>;

final class _Clock implements Clock {
  DateTime current = DateTime.utc(2026, 12, 11, 10);

  @override
  DateTime now() => current;
}

/// Serveur simulé : chaque préparation attend que le test la termine.
final class _Server {
  final asked = <String>[];
  final _pending = <String, List<Completer<_Outcome>>>{};

  Future<_Outcome> prepare(TrackId track) {
    asked.add(track.value);
    final completer = Completer<_Outcome>();
    _pending.putIfAbsent(track.value, () => []).add(completer);
    return completer.future;
  }

  Future<void> finish(String id, [_Outcome outcome = const Success(null)]) {
    _pending[id]!.removeAt(0).complete(outcome);
    return pumpEventQueue();
  }

  int get running => _pending.values.fold(0, (n, list) => n + list.length);
}

TrackId _id(String name) =>
    TrackId.create(name.padRight(11, '_'))
        .fold((id) => id, (f) => throw StateError(f.code));

String _raw(String name) => name.padRight(11, '_');

final class _Harness {
  final server = _Server();
  final clock = _Clock();
  late final preparations = StreamPreparations(
    server.prepare,
    clock: clock,
    parallel: 2,
  );

  void keep(List<String> names) =>
      preparations.keep([for (final name in names) _id(name)]);

  Future<_Outcome> ready(String name) => preparations.ready(_id(name));
}

void main() {
  test('should prepare a track once while its preparation runs', () async {
    final h = _Harness();

    final first = h.ready('a');
    final second = h.ready('a');
    await h.server.finish(_raw('a'));

    expect(h.server.asked, [_raw('a')]);
    expect(await first, isA<Success<void, PlaybackFailure>>());
    expect(await second, isA<Success<void, PlaybackFailure>>());
  });

  test('should reuse a finished preparation', () async {
    final h = _Harness()..keep(['a']);
    await h.server.finish(_raw('a'));

    await h.ready('a');

    expect(h.server.asked, [_raw('a')]);
  });

  test('should prepare again once the server may have forgotten', () async {
    final h = _Harness()..keep(['a']);
    await h.server.finish(_raw('a'));

    h.clock.current = h.clock.current.add(const Duration(minutes: 31));
    unawaited(h.ready('a'));

    expect(h.server.asked, [_raw('a'), _raw('a')]);
  });

  test('should prepare the kept tracks in order, a few at a time', () async {
    final h = _Harness()..keep(['a', 'b', 'c', 'd']);

    expect(h.server.asked, [_raw('a'), _raw('b')]);

    await h.server.finish(_raw('a'));

    expect(h.server.asked, [_raw('a'), _raw('b'), _raw('c')]);
    expect(h.server.running, 2);
  });

  test('should prepare a chosen track at once, ahead of the others', () async {
    final h = _Harness()..keep(['a', 'b', 'c']);

    unawaited(h.ready('z'));

    expect(h.server.asked, [_raw('a'), _raw('b'), _raw('z')]);
  });

  test('should let a running preparation finish when moving on', () async {
    final h = _Harness()
      ..keep(['a', 'b'])
      // Le titre suivant est choisi : « a » sort de la file gardée.
      ..keep(['b', 'c']);
    final waited = h.ready('a');
    await h.server.finish(_raw('a'));

    expect(await waited, isA<Success<void, PlaybackFailure>>());
    expect(h.server.asked.where((id) => id == _raw('a')), hasLength(1));
  });

  test('should forget the tracks no longer kept', () async {
    final h = _Harness()..keep(['a']);
    await h.server.finish(_raw('a'));

    h.keep(['b']);
    unawaited(h.ready('a'));

    expect(h.server.asked, [_raw('a'), _raw('b'), _raw('a')]);
  });

  test('should forget a finished preparation no longer kept', () async {
    final h = _Harness()
      ..keep(['a'])
      ..keep(['b']);
    await h.server.finish(_raw('a'));

    unawaited(h.ready('a'));

    expect(h.server.asked, [_raw('a'), _raw('b'), _raw('a')]);
  });

  test('should report a failure and try again only when asked', () async {
    final h = _Harness()..keep(['a']);
    final waited = h.ready('a');
    await h.server.finish(_raw('a'), const Err(PlaybackFailure.offline));

    h.keep(['a']);

    expect((await waited).fold((_) => null, (f) => f), PlaybackFailure.offline);
    expect(h.server.asked, [_raw('a')]);

    unawaited(h.ready('a'));

    expect(h.server.asked, [_raw('a'), _raw('a')]);
  });
}
