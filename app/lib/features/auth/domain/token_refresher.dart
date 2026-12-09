import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';

/// Échange un jeton de rafraîchissement contre un nouveau jeton d'accès.
abstract interface class TokenRefresher {
  /// Nouveaux jetons ; leur jeton de rafraîchissement est `null` quand Google
  /// garde le précédent. [SessionFailure.expired] si Google refuse.
  Future<Result<SessionTokens, SessionFailure>> refresh(String refreshToken);
}
