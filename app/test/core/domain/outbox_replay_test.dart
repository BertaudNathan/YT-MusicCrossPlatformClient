import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/outbox_replay.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';

import '../../features/auth/application/auth_fakes.dart';

/// Envoi factice : répond les issues données, dans l'ordre, et note les
/// modifications envoyées.
final class _Sender implements ChangeSender {
  new(this.outcomes);

  final List<SendOutcome> outcomes;
  final sent = <String>[];

  @override
  Future<SendOutcome> send(PendingChange change) async {
    sent.add(change.target);
    return outcomes.isEmpty ? SendOutcome.sent : outcomes.removeAt(0);
  }
}

typedef _Setup = ({ReplayOutbox replay, MemoryOutbox outbox, FakeClock clock});

Future<_Setup> _with(_Sender sender, List<String> targets) async {
  final outbox = MemoryOutbox();
  final clock = FakeClock();
  for (final (index, target) in targets.indexed) {
    await outbox.put(
      operation: 'op',
      target: target,
      payload: '',
      at: clock.now().add(Duration(seconds: index)),
    );
  }
  return (
    replay: ReplayOutbox(outbox, {'op': sender}, clock),
    outbox: outbox,
    clock: clock,
  );
}

void main() {
  test('should send every change in order and forget it', () async {
    final sender = _Sender([]);
    final setup = await _with(sender, ['a', 'b']);

    final next = await setup.replay();

    expect(sender.sent, ['a', 'b']);
    expect(await setup.outbox.pending(), isEmpty);
    expect(next, isNull);
  });

  test('should stop at a change to retry and keep the order', () async {
    final sender = _Sender([SendOutcome.retryLater]);
    final setup = await _with(sender, ['a', 'b']);

    final next = await setup.replay();

    expect(sender.sent, ['a']);
    final first = (await setup.outbox.pending()).first;
    expect(first.attempts, 1);
    expect(next, testNow.add(const Duration(seconds: 30)));
    expect(first.nextAttemptAt, next);
  });

  test('should wait for a postponed change before sending it again', () async {
    final sender = _Sender([SendOutcome.retryLater]);
    final setup = await _with(sender, ['a']);
    await setup.replay();

    final next = await setup.replay();

    expect(sender.sent, ['a']);
    expect(next, testNow.add(const Duration(seconds: 30)));

    setup.clock.current = next!;
    await setup.replay();
    expect(sender.sent, ['a', 'a']);
    expect(await setup.outbox.pending(), isEmpty);
  });

  test('should mark a rejected change as failed and go on', () async {
    final sender = _Sender([SendOutcome.rejected]);
    final setup = await _with(sender, ['a', 'b']);

    await setup.replay();

    expect(sender.sent, ['a', 'b']);
    expect((await setup.outbox.watch().first).single.failed, isTrue);
  });

  test('should stop without counting an attempt when signed out', () async {
    final sender = _Sender([SendOutcome.signedOut]);
    final setup = await _with(sender, ['a', 'b']);

    final next = await setup.replay();

    expect(sender.sent, ['a']);
    expect((await setup.outbox.pending()).first.attempts, 0);
    expect(next, isNull);
  });

  test('should fail a change that no sender knows', () async {
    final setup = await _with(_Sender([]), []);
    await setup.outbox.put(
      operation: 'unknown',
      target: 'a',
      payload: '',
      at: testNow,
    );

    await setup.replay();

    expect((await setup.outbox.watch().first).single.failed, isTrue);
  });

  test('should wait longer after each attempt, one hour at most', () {
    expect(backoffAfter(0), const Duration(seconds: 30));
    expect(backoffAfter(1), const Duration(minutes: 1));
    expect(backoffAfter(3), const Duration(minutes: 4));
    expect(backoffAfter(20), const Duration(hours: 1));
  });
}
