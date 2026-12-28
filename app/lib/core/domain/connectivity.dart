import 'dart:async';

import 'package:ytmusic_client/core/domain/clock.dart';

/// Accès réel au serveur (offline.md) : le réseau de l'appareil ne suffit
/// pas, le serveur doit répondre.
enum ConnectivityStatus {
  /// Le serveur répond : synchronisation, recherche et streaming possibles.
  online,

  /// Pas de réseau, ou le serveur ne répond pas : seul le contenu gardé sur
  /// l'appareil est disponible.
  offline,
}

/// Demande au serveur s'il répond.
abstract interface class ServerProbe {
  Future<bool> isReachable();
}

/// Attente entre deux sondes quand le réseau est là mais pas le serveur.
const retryProbeEvery = Duration(seconds: 30);

/// Suit l'accès au serveur : sans réseau, hors connexion tout de suite ;
/// avec, le serveur est sondé, puis de nouveau toutes les
/// [retryProbeEvery] tant qu'il ne répond pas.
final class ConnectivityWatch {
  /// Le premier flux dit, à chaque changement, si l'appareil a un réseau.
  const new(this._network, this._probe, this._delay);

  final Stream<bool> _network;
  final ServerProbe _probe;
  final Delay _delay;

  /// État courant puis chaque changement, jamais deux fois le même.
  Stream<ConnectivityStatus> statuses() {
    late final StreamController<ConnectivityStatus> statuses;
    StreamSubscription<bool>? changes;
    ConnectivityStatus? last;
    var generation = 0;

    void tell(ConnectivityStatus status) {
      if (status == last || statuses.isClosed) return;
      last = status;
      statuses.add(status);
    }

    Future<void> check(bool hasNetwork) async {
      final current = ++generation;
      if (!hasNetwork) return tell(ConnectivityStatus.offline);
      while (current == generation && !statuses.isClosed) {
        final reachable = await _probe.isReachable();
        if (current != generation) return;
        tell(
          reachable ? ConnectivityStatus.online : ConnectivityStatus.offline,
        );
        if (reachable) return;
        await _delay(retryProbeEvery);
      }
    }

    statuses = StreamController(
      onListen: () => changes = _network.listen((has) => unawaited(check(has))),
      onCancel: () {
        generation++;
        return changes?.cancel();
      },
    );
    return statuses.stream;
  }
}
