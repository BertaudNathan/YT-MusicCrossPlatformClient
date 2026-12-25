import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';

final _at = DateTime.utc(2026, 12, 15, 9);

/// Comportement attendu de toute [Outbox].
void outboxContract(Future<Outbox> Function() open) {
  test('should hold no change at first', () async {
    final outbox = await open();

    expect(await outbox.pending(), isEmpty);
    expect(await outbox.watch().first, isEmpty);
  });

  test('should give back the changes in the order they were made', () async {
    final outbox = await open();

    await outbox.put(
      operation: 'track.rating',
      target: 'a',
      payload: '{"liked":true}',
      at: _at,
    );
    await outbox.put(
      operation: 'track.rating',
      target: 'b',
      payload: '{"liked":false}',
      at: _at.add(const Duration(seconds: 1)),
    );

    final pending = await outbox.pending();
    expect([for (final c in pending) c.target], ['a', 'b']);
    final first = pending.first;
    expect(
      (first.operation, first.payload, first.createdAt, first.attempts),
      ('track.rating', '{"liked":true}', _at, 0),
    );
    expect((first.nextAttemptAt, first.failed), (null, false));
    expect(first.id, isNot(pending.last.id));
  });

  test('should keep the order of changes made at the same time', () async {
    final outbox = await open();
    // Un horodatage en texte ne se trie pas toujours comme les heures.
    for (final (target, micros) in [('c', 0), ('a', 0), ('b', 1), ('d', 0)]) {
      await outbox.put(
        operation: 'op',
        target: target,
        payload: '',
        at: _at.add(Duration(microseconds: micros)),
      );
    }

    expect(
      [for (final c in await outbox.pending()) c.target],
      ['c', 'a', 'b', 'd'],
    );
  });

  test('should replace a change to the same target not sent yet', () async {
    final outbox = await open();
    await outbox.put(operation: 'op', target: 'a', payload: '1', at: _at);
    final replaced = (await outbox.pending()).single;

    await outbox.put(
      operation: 'op',
      target: 'a',
      payload: '2',
      at: _at.add(const Duration(minutes: 1)),
    );

    final change = (await outbox.pending()).single;
    expect(change.payload, '2');
    expect(change.id, isNot(replaced.id));
  });

  test('should keep changes of other operations on the same target', () async {
    final outbox = await open();

    await outbox.put(operation: 'one', target: 'a', payload: '1', at: _at);
    await outbox.put(operation: 'two', target: 'a', payload: '2', at: _at);

    expect(await outbox.pending(), hasLength(2));
  });

  test('should forget a change once sent', () async {
    final outbox = await open();
    await outbox.put(operation: 'op', target: 'a', payload: '1', at: _at);

    await outbox.remove((await outbox.pending()).single.id);

    expect(await outbox.pending(), isEmpty);
  });

  test('should count the attempts of a postponed change', () async {
    final outbox = await open();
    await outbox.put(operation: 'op', target: 'a', payload: '1', at: _at);
    final id = (await outbox.pending()).single.id;
    final later = _at.add(const Duration(minutes: 5));

    await outbox.postpone(id, until: later);

    final change = (await outbox.pending()).single;
    expect((change.attempts, change.nextAttemptAt), (1, later));
  });

  test('should keep a failed change visible but no longer pending', () async {
    final outbox = await open();
    await outbox.put(operation: 'op', target: 'a', payload: '1', at: _at);

    await outbox.markFailed((await outbox.pending()).single.id);

    expect(await outbox.pending(), isEmpty);
    expect((await outbox.watch().first).single.failed, isTrue);
  });

  test(
    'should replace a failed change, not to send it after the new',
    () async {
      final outbox = await open();
      await outbox.put(operation: 'op', target: 'a', payload: '1', at: _at);
      await outbox.markFailed((await outbox.pending()).single.id);

      await outbox.put(operation: 'op', target: 'a', payload: '2', at: _at);

      expect((await outbox.watch().first).single.payload, '2');
    },
  );

  test('should send again a failed change, from scratch', () async {
    final outbox = await open();
    await outbox.put(operation: 'op', target: 'a', payload: '1', at: _at);
    final id = (await outbox.pending()).single.id;
    await outbox.postpone(id, until: _at.add(const Duration(minutes: 5)));
    await outbox.markFailed(id);

    await outbox.retry(id);

    final change = (await outbox.pending()).single;
    expect(
      (change.id, change.failed, change.attempts, change.nextAttemptAt),
      (id, false, 0, null),
    );
  });

  test('should tell the watchers about every change', () async {
    final outbox = await open();
    final seen = <int>[];
    final watching = outbox.watch().listen((all) => seen.add(all.length));
    addTearDown(watching.cancel);
    await pumpEventQueue();

    await outbox.put(operation: 'op', target: 'a', payload: '1', at: _at);
    await pumpEventQueue();

    expect(seen.first, 0);
    expect(seen.last, 1);
  });
}
