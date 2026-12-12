import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';

/// Réseau décrit par `connectivity_plus` : en données mobiles seulement
/// quand ni le Wi-Fi ni l'Ethernet n'est là. Un réseau inconnu ne compte
/// pas : mieux vaut une qualité trop haute qu'une écoute dégradée sans
/// raison.
NetworkKind networkKindOf(List<ConnectivityResult> results) {
  final unmetered = results.any(
    (result) =>
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet,
  );
  if (unmetered) return NetworkKind.unmetered;
  return results.contains(ConnectivityResult.mobile)
      ? NetworkKind.mobile
      : NetworkKind.unmetered;
}

/// Réseau de l'appareil, maintenant puis à chaque changement.
Stream<NetworkKind> networkKinds(Connectivity connectivity) async* {
  yield networkKindOf(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(networkKindOf);
}
