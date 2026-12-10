import 'package:dio/dio.dart';
import 'package:ytmusic_client/features/auth/domain/session_probe.dart';

/// Vérification par `GET /v1/me`, avec le client HTTP authentifié : un jeton
/// refusé y est rafraîchi, et un rafraîchissement refusé expire la session.
final class HttpSessionProbe implements SessionProbe {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<void> confirm() async {
    try {
      await _dio.get<Object?>('/v1/me');
    } on DioException {
      // Hors-ligne ou refus : la session elle-même tire les conséquences.
    }
  }
}
