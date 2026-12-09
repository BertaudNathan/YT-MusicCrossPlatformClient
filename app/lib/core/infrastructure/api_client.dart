import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Adresse du serveur, fixée au build :
/// `flutter run --dart-define=API_BASE_URL=https://api.exemple.org`.
///
/// Par défaut, le serveur local de développement (`dev.ps1`). Un build
/// distribué doit toujours viser une adresse HTTPS (securite.md, A02).
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8000',
);

/// Client HTTP du serveur. Aucun intercepteur de journalisation : les
/// requêtes portent des jetons (securite.md, A09).
final apiClientProvider = Provider<Dio>((ref) {
  final dio = Dio(apiBaseOptions());
  ref.onDispose(dio.close);
  return dio;
});

/// Réglages communs des clients HTTP du serveur.
BaseOptions apiBaseOptions() => BaseOptions(
  baseUrl: apiBaseUrl,
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 20),
  contentType: Headers.jsonContentType,
);
