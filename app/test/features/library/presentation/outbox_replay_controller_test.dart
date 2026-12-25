import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';

/// Envoi factice : chaque modification arrive au compte.
final class _Sent implements ChangeSender {
  final targets = <String>[];

  /// Prochain envoi interrompu, comme par une base fermée.
  bool breaks = false;

  @override
  Future<SendOutcome> send(PendingChange change) async {
    if (breaks) {
      breaks = false;
      throw StateError('closed');
    }
    targets.add(change.target);
    return SendOutcome.sent;
  }
}

typedef _Setup = ({
  StreamController<ConnectivityStatus> statuses,
  _Sent sent,
  MemoryOutbox outbox,
  ProviderContainer container,
});

Future<_Setup> _replaying() async {
  final statuses = StreamController<ConnectivityStatus>();
  final sent = _Sent();
  final outbox = MemoryOutbox();
  await outbox.put(
    operation: 'op',
    target: 'a',
    payload: '',
    at: DateTime.utc(2026, 12, 17),
  );
  final container = ProviderContainer(
    overrides: [
      outboxProvider.overrideWithValue(outbox),
      changeSendersProvider.overrideWithValue({'op': sent}),
      connectivityStatusProvider.overrideWith((ref) => statuses.stream),
    ],
  );
  addTearDown(container.dispose);
  container.listen(outboxReplayProvider, (_, _) {});
  return (statuses: statuses, sent: sent, outbox: outbox, container: container);
}

void main() {
  test('should send the waiting changes once the server answers', () async {
    final setup = await _replaying();

    setup.statuses.add(ConnectivityStatus.offline);
    await pumpEventQueue();
    expect(setup.sent.targets, isEmpty);

    setup.statuses.add(ConnectivityStatus.online);
    await pumpEventQueue();

    expect(setup.sent.targets, ['a']);
    expect(await setup.outbox.pending(), isEmpty);
  });

  test('should replay again after an interrupted replay', () async {
    final setup = await _replaying();
    final replay = setup.container.read(outboxReplayProvider.notifier);
    setup.sent.breaks = true;
    await expectLater(replay.replay(), throwsStateError);

    await replay.replay();

    expect(setup.sent.targets, ['a']);
  });

  test('should send the waiting changes when online at launch', () async {
    final setup = await _replaying();

    setup.statuses.add(ConnectivityStatus.online);
    await pumpEventQueue();

    expect(setup.sent.targets, ['a']);
  });
}
