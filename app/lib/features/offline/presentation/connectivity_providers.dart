import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/infrastructure/api_client.dart';
import 'package:ytmusic_client/core/infrastructure/server_probe.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';

/// Délai d'une sonde : au-delà, le serveur est considéré hors d'atteinte.
const _probeTimeout = Duration(seconds: 5);

/// Sonde du serveur, avec des délais courts.
final serverProbeProvider = Provider<ServerProbe>((ref) {
  final dio = Dio(
    apiBaseOptions().copyWith(
      connectTimeout: _probeTimeout,
      receiveTimeout: _probeTimeout,
    ),
  );
  ref.onDispose(dio.close);
  return HttpServerProbe(dio);
});

/// Présence d'un réseau sur l'appareil, à chaque changement.
final networkPresenceProvider = Provider<Stream<bool>>(
  (ref) => networkPresence(Connectivity()),
);

/// Accès réel au serveur (US-OFFLINE-05), maintenant puis à chaque
/// changement.
final StreamProvider<ConnectivityStatus> connectivityStatusProvider =
    StreamProvider<ConnectivityStatus>(
      (ref) => ConnectivityWatch(
        ref.watch(networkPresenceProvider),
        ref.watch(serverProbeProvider),
        ref.watch(delayProvider),
      ).statuses(),
    );
