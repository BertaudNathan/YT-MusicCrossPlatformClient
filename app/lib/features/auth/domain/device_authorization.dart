import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

const _maxUserCodeLength = 32;

/// Réponse de Google invalide pour la connexion par code.
final class InvalidDeviceAuthorizationFailure extends Failure {
  const new() : super('invalid_device_authorization');
}

/// Code de connexion à afficher, et code d'appareil à présenter pendant
/// l'attente (flux OAuth « appareil », ADR 0003).
@immutable
final class DeviceAuthorization {
  const new _({
    required this.deviceCode,
    required this.userCode,
    required this.verificationUri,
    required this.expiresAt,
    required this.interval,
  });

  /// Valide la réponse du serveur. L'adresse de vérification doit être une page
  /// Google en HTTPS : l'app ne doit jamais ouvrir une autre page (OWASP A10).
  static Result<DeviceAuthorization, InvalidDeviceAuthorizationFailure> create({
    required String deviceCode,
    required String userCode,
    required String verificationUrl,
    required int expiresInSeconds,
    required int intervalSeconds,
    required DateTime now,
  }) {
    final code = userCode.trim();
    final uri = Uri.tryParse(verificationUrl);
    final isValid =
        deviceCode.isNotEmpty &&
        code.isNotEmpty &&
        code.length <= _maxUserCodeLength &&
        uri != null &&
        _isGooglePage(uri) &&
        expiresInSeconds > 0 &&
        intervalSeconds > 0;
    if (!isValid) return const Err(InvalidDeviceAuthorizationFailure());
    return Success(
      DeviceAuthorization._(
        deviceCode: deviceCode,
        userCode: code,
        verificationUri: uri,
        expiresAt: now.add(Duration(seconds: expiresInSeconds)),
        interval: Duration(seconds: intervalSeconds),
      ),
    );
  }

  static bool _isGooglePage(Uri uri) =>
      uri.scheme == 'https' &&
      (uri.host == 'google.com' || uri.host.endsWith('.google.com'));

  /// Code opaque présenté au serveur ; jamais affiché ni journalisé.
  final String deviceCode;

  /// Code que l'utilisateur saisit sur la page Google.
  final String userCode;

  /// Page Google où saisir le code.
  final Uri verificationUri;

  /// Instant après lequel le code n'est plus valable.
  final DateTime expiresAt;

  /// Délai minimal entre deux vérifications.
  final Duration interval;

  /// Vrai si le code n'est plus valable à [now].
  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  /// Code épelé caractère par caractère pour le lecteur d'écran.
  String get spokenUserCode => userCode.split('').join(' ');

  @override
  String toString() => 'DeviceAuthorization($userCode, ***)';
}
