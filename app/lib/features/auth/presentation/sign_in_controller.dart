import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/application/await_device_sign_in.dart';
import 'package:ytmusic_client/features/auth/application/complete_sign_in.dart';
import 'package:ytmusic_client/features/auth/application/start_device_sign_in.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';

/// État de l'écran de connexion par code.
@immutable
sealed class SignInState {
  const new();
}

/// Code en cours de demande.
final class SignInLoading extends SignInState {
  const new();
}

/// Code affiché, en attente de la validation sur la page Google.
final class SignInWaiting extends SignInState {
  const new(this.authorization);

  /// Code affiché.
  final DeviceAuthorization authorization;
}

/// Connexion interrompue ; l'utilisateur peut demander un nouveau code.
final class SignInFailed extends SignInState {
  const new(this.failure);

  /// Raison de l'échec.
  final SignInFailure failure;
}

/// Connexion par code, liée à l'écran : quitter l'écran arrête l'attente.
final NotifierProvider<SignInController, SignInState> signInControllerProvider =
    NotifierProvider.autoDispose<SignInController, SignInState>(
      SignInController.new,
    );

/// Mène la connexion par code : code, attente, puis compte connecté.
class SignInController extends Notifier<SignInState> {
  // Chaque demande de code a son numéro : une attente plus ancienne s'arrête.
  int _attempt = 0;

  @override
  SignInState build() {
    unawaited(_run(++_attempt));
    return const SignInLoading();
  }

  /// Abandonne le code affiché et en demande un nouveau.
  void restart() {
    state = const SignInLoading();
    unawaited(_run(++_attempt));
  }

  bool _isStale(int attempt) => !ref.mounted || attempt != _attempt;

  Future<void> _run(int attempt) async {
    final repository = ref.read(deviceSignInRepositoryProvider);
    final code = await StartDeviceSignIn(repository)();
    if (_isStale(attempt)) return;
    switch (code) {
      case Err(:final failure):
        state = SignInFailed(failure);
      case Success(value: final authorization):
        state = SignInWaiting(authorization);
        await _awaitValidation(authorization, attempt);
    }
  }

  Future<void> _awaitValidation(
    DeviceAuthorization authorization,
    int attempt,
  ) async {
    final repository = ref.read(deviceSignInRepositoryProvider);
    final complete = CompleteSignIn(repository, ref.read(sessionStoreProvider));
    final tokens = await AwaitDeviceSignIn(
      repository: repository,
      clock: ref.read(clockProvider),
      delay: ref.read(delayProvider),
    )(authorization, isCancelled: () => _isStale(attempt));
    if (_isStale(attempt)) return;
    final account = switch (tokens) {
      Success(value: final tokens) => await complete(tokens),
      Err(:final failure) => Err<Account, SignInFailure>(failure),
    };
    if (_isStale(attempt)) return;
    switch (account) {
      case Success(:final value):
        ref.read(authStateProvider.notifier).signedIn(value);
      case Err(:final failure):
        state = SignInFailed(failure);
    }
  }
}
