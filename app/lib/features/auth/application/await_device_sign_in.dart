import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';
import 'package:ytmusic_client/features/auth/domain/device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/domain/poll_result.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

/// Délai ajouté quand Google demande de ralentir (RFC 8628, § 3.5).
const _slowDownStep = Duration(seconds: 5);

/// Attend que l'utilisateur valide le code sur la page Google.
///
/// Une coupure réseau passagère n'interrompt pas l'attente : on réessaie
/// jusqu'à l'expiration du code.
final class AwaitDeviceSignIn {
  const new({
    required this._repository,
    required this._clock,
    required this._delay,
  });

  final DeviceSignInRepository _repository;
  final Clock _clock;
  final Delay _delay;

  Future<Result<SessionTokens, SignInFailure>> call(
    DeviceAuthorization authorization, {
    required bool Function() isCancelled,
  }) async {
    var interval = authorization.interval;
    while (true) {
      await _delay(interval);
      if (isCancelled()) return const Err(SignInFailure.cancelled);
      if (authorization.isExpiredAt(_clock.now())) {
        return const Err(SignInFailure.expired);
      }
      switch (await _repository.poll(authorization)) {
        case Success(value: PollGranted(:final tokens)):
          return Success(tokens);
        case Success(value: PollSlowDown()):
          interval += _slowDownStep;
        case Success(value: PollPending()) ||
            Err(failure: SignInFailure.network):
          break;
        case Err(:final failure):
          return Err(failure);
      }
    }
  }
}
