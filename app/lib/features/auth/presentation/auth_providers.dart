import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/infrastructure/api_client.dart';
import 'package:ytmusic_client/features/auth/domain/device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/infrastructure/secure_session_store.dart';

// Assemblage de la feature auth : seul endroit où la présentation connaît les
// implémentations ; les tests remplacent ces providers par des doubles.

/// Heure courante.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Attente entre deux vérifications de la connexion par code.
final delayProvider = Provider<Delay>((ref) => Future<void>.delayed);

/// Stockage sécurisé de la session.
final sessionStoreProvider = Provider<SessionStore>(
  (ref) => const SecureSessionStore(FlutterSecureStorage()),
);

/// Connexion par code, relayée par le serveur.
final deviceSignInRepositoryProvider = Provider<DeviceSignInRepository>(
  (ref) => HttpDeviceSignInRepository(
    ref.watch(apiClientProvider),
    ref.watch(clockProvider),
  ),
);

/// Ouvre une page dans le navigateur du système, jamais dans une WebView
/// (Google l'interdit ; securite.md, A07).
typedef UrlOpener = Future<bool> Function(Uri uri);

/// Ouverture des pages externes.
final urlOpenerProvider = Provider<UrlOpener>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
