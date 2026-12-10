import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

/// Identifie le compte des nouveaux jetons et garde la session sur l'appareil.
final class CompleteSignIn {
  const new(this._repository, this._store);

  final DeviceSignInRepository _repository;
  final SessionStore _store;

  Future<Result<Account, SignInFailure>> call(SessionTokens tokens) async {
    switch (await _repository.fetchAccount(tokens)) {
      case Err(:final failure):
        return Err(failure);
      case Success(value: final account):
        final session = StoredSession(account: account, tokens: tokens);
        final saved = await _store.save(session);
        return switch (saved) {
          Success() => Success(account),
          Err(:final failure) => Err(failure),
        };
    }
  }
}
