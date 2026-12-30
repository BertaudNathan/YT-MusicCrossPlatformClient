import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/application/track_navigation.dart';
import 'package:ytmusic_client/features/stats/application/erase_listening.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';

import '../stats_fakes.dart';
import 'listening_harness.dart';

void main() {
  test('should erase what is asked, and only that', () async {
    final l = Listener();
    for (final year in [2024, 2025]) {
      await l.store.save(listeningOf(year, startedAt: DateTime.utc(year, 6)));
    }

    expect(
      await EraseListening(l.store, null)(const ListensOfYear(2024)),
      isTrue,
    );

    expect(await l.store.years(), [2025]);
  });

  test('should tell when it failed', () async {
    final l = Listener()..store.broken = true;

    expect(
      await EraseListening(l.store, l.recorder)(const EveryListen()),
      isFalse,
    );
  });

  for (final (name, scopeOf) in [
    ('it', (Listener l) => OneListen(l.store.saved.last.id)),
    ('its year', (Listener _) => const ListensOfYear(2026)),
    ('the years before', (Listener _) => const ListensBefore(2027)),
    ('everything', (Listener _) => const EveryListen()),
  ]) {
    test('should not bring back the current listen after $name', () async {
      final l = Listener();
      await l.start();
      l.listen(25);
      await pumpEventQueue();
      expect(await l.heard(), [('one', 20)]);

      await EraseListening(l.store, l.recorder)(scopeOf(l));
      l.listen(40);
      await l.session.toggle();
      await pumpEventQueue();
      expect(await l.heard(), isEmpty);

      await l.session.next();
      await pumpEventQueue();
      l.listen(15, from: 0);
      await l.session.toggle();
      await pumpEventQueue();
      expect(await l.heard(), [('two', 15)]);
    });
  }

  test('should not keep a current listen that was not saved yet', () async {
    final l = Listener();
    await l.start();
    l.listen(5);

    await EraseListening(l.store, l.recorder)(const EveryListen());
    l.listen(20);
    await pumpEventQueue();

    expect(await l.heard(), isEmpty);
  });

  test('should go on recording when another listen is erased', () async {
    final l = Listener();
    await l.store.save(listeningOf(99, startedAt: DateTime.utc(2026, 6)));
    await l.start();
    l.listen(12);

    await EraseListening(l.store, l.recorder)(OneListen(eventIdOf(99)));
    l.listen(10);
    await l.session.toggle();
    await pumpEventQueue();

    expect(await l.heard(), [('one', 22)]);
  });
}
