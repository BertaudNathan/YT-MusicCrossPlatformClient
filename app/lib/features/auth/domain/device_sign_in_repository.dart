import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';
import 'package:ytmusic_client/features/auth/domain/poll_result.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

/// Connexion par code, relayée par le serveur (ADR 0003).
abstract interface class DeviceSignInRepository {
  /// Demande un code à afficher.
  Future<Result<DeviceAuthorization, SignInFailure>> requestCode();

  /// Vérifie une fois si l'utilisateur a validé le code.
  Future<Result<PollResult, SignInFailure>> poll(
    DeviceAuthorization authorization,
  );

  /// Identifie le compte propriétaire des jetons.
  Future<Result<Account, SignInFailure>> fetchAccount(SessionTokens tokens);
}
