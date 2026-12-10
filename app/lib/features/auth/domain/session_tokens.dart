import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

/// Jetons Google invalides (vides ou durée négative).
final class InvalidSessionTokensFailure extends Failure {
  const new() : super('invalid_session_tokens');
}

/// Jetons OAuth de la session. Secrets : gardés uniquement dans le stockage
/// sécurisé, jamais journalisés ([toString] masqué).
@immutable
final class SessionTokens {
  const new _({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  /// Jetons reçus de Google, valables [expiresInSeconds] à partir de [now].
  static Result<SessionTokens, InvalidSessionTokensFailure> create({
    required String accessToken,
    required String? refreshToken,
    required int expiresInSeconds,
    required DateTime now,
  }) {
    if (expiresInSeconds < 0) return const Err(InvalidSessionTokensFailure());
    return restore(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: now.add(Duration(seconds: expiresInSeconds)),
    );
  }

  /// Jetons relus depuis le stockage sécurisé.
  static Result<SessionTokens, InvalidSessionTokensFailure> restore({
    required String accessToken,
    required String? refreshToken,
    required DateTime expiresAt,
  }) {
    final isValid =
        accessToken.isNotEmpty && (refreshToken?.isNotEmpty ?? true);
    if (!isValid) return const Err(InvalidSessionTokensFailure());
    return Success(
      SessionTokens._(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: expiresAt,
      ),
    );
  }

  /// Jeton d'accès, envoyé au serveur à chaque requête.
  final String accessToken;

  /// Jeton de rafraîchissement, s'il a été délivré.
  final String? refreshToken;

  /// Instant d'expiration du jeton d'accès.
  final DateTime expiresAt;

  /// Marge avant l'expiration : un jeton qui expire pendant la requête serait
  /// refusé par le serveur.
  static const refreshMargin = Duration(minutes: 1);

  /// Vrai si le jeton d'accès doit être rafraîchi avant d'être envoyé.
  bool needsRefreshAt(DateTime now) =>
      !now.isBefore(expiresAt.subtract(refreshMargin));

  /// Jetons après rafraîchissement par [fresh] ; Google ne renvoie pas
  /// toujours de jeton de rafraîchissement : le précédent est alors gardé.
  SessionTokens renewedBy(SessionTokens fresh) => SessionTokens._(
    accessToken: fresh.accessToken,
    refreshToken: fresh.refreshToken ?? refreshToken,
    expiresAt: fresh.expiresAt,
  );

  @override
  bool operator ==(Object other) =>
      other is SessionTokens &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken &&
      other.expiresAt == expiresAt;

  @override
  int get hashCode => Object.hash(accessToken, refreshToken, expiresAt);

  @override
  String toString() => 'SessionTokens(***)';
}
