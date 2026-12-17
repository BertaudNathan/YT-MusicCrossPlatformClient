import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';

/// Sonde factice : répond [reachable] ; retient chaque essai.
final class _Probe implements ServerProbe {
  bool reachable = true;
  int probes = 0;

  @override
  Future<bool> isReachable() async {
    probes++;
    return reachable;
  }
}

/// Attentes pilotées par le test : chacune se termine quand il la libère.
final class _Waits {
  final pending = <Completer<void>>[];
  final durations = <Duration>[];

  Future<void> call(Duration duration) {
    durations.add(duration);
    final wait = Completer<void>();
    pending.add(wait);
    return wait.future;
  }

  void releaseAll() {
    for (final wait in List.of(pending)) {
      if (!wait.isCompleted) wait.complete();
    }
    pending.clear();
  }
}

typedef _Setup = ({
  StreamController<bool> network,
  _Probe probe,
  _Waits waits,
  List<ConnectivityStatus> seen,
});

Future<_Setup> _watch() async {
  final network = StreamController<bool>();
  final probe = _Probe();
  final waits = _Waits();
  final seen = <ConnectivityStatus>[];
  final watching = ConnectivityWatch(
    network.stream,
    probe,
    waits.call,
  ).statuses().listen(seen.add);
  addTearDown(watching.cancel);
  return (network: network, probe: probe, waits: waits, seen: seen);
}

void main() {
  test('should be online when the server answers', () async {
    final setup = await _watch();

    setup.network.add(true);
    await pumpEventQueue();

    expect(setup.seen, [ConnectivityStatus.online]);
  });

  test('should be offline at once without any network', () async {
    final setup = await _watch();

    setup.network.add(false);
    await pumpEventQueue();

    expect(setup.seen, [ConnectivityStatus.offline]);
    expect(setup.probe.probes, 0);
  });

  test(
    'should be offline when the network does not reach the server',
    () async {
      final setup = await _watch();
      setup.probe.reachable = false;

      setup.network.add(true);
      await pumpEventQueue();

      expect(setup.seen, [ConnectivityStatus.offline]);
    },
  );

  test('should probe again later while the server is out of reach', () async {
    final setup = await _watch();
    setup.probe.reachable = false;
    setup.network.add(true);
    await pumpEventQueue();

    setup.probe.reachable = true;
    setup.waits.releaseAll();
    await pumpEventQueue();

    expect(setup.waits.durations.first, retryProbeEvery);
    expect(setup.seen, [ConnectivityStatus.offline, ConnectivityStatus.online]);
  });

  test('should tell each change once', () async {
    final setup = await _watch();

    setup.network
      ..add(true)
      ..add(true)
      ..add(false)
      ..add(false)
      ..add(true);
    await pumpEventQueue();

    expect(setup.seen, [
      ConnectivityStatus.online,
      ConnectivityStatus.offline,
      ConnectivityStatus.online,
    ]);
  });

  test('should drop a late answer once the network changed', () async {
    final setup = await _watch();
    setup.probe.reachable = false;
    setup.network.add(true);
    await pumpEventQueue();

    setup.network.add(false);
    await pumpEventQueue();
    setup.probe.reachable = true;
    setup.waits.releaseAll();
    await pumpEventQueue();

    expect(setup.seen, [ConnectivityStatus.offline]);
  });
}
