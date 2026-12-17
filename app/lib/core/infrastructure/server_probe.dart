import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';

/// Sonde `GET /v1/health` : le serveur répond s'il renvoie 200.
final class HttpServerProbe implements ServerProbe {
  /// Le client doit avoir des délais courts : une sonde ne fait pas attendre.
  const new(this._dio);

  final Dio _dio;

  @override
  Future<bool> isReachable() async {
    try {
      final response = await _dio.get<Object?>('/v1/health');
      return response.statusCode == 200;
    } on DioException {
      return false;
    }
  }
}

/// L'appareil a-t-il un réseau ? `connectivity_plus` ne dit pas s'il mène
/// à Internet : la sonde le confirme.
bool hasNetwork(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);

/// Présence d'un réseau, maintenant puis à chaque changement.
Stream<bool> networkPresence(Connectivity connectivity) async* {
  yield hasNetwork(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(hasNetwork);
}
