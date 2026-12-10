import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/poll_result.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_controller.dart';

import '../application/auth_fakes.dart';

final class _Harness {
  new({Future<void> Function(Duration)? delay}) {
    container = ProviderContainer(
      overrides: [
        deviceSignInRepositoryProvider.overrideWithValue(repository),
        sessionStoreProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(clock),
        delayProvider.overrideWithValue(delay ?? clock.delay),
      ],
    );
    addTearDown(container.dispose);
  }

  final repository = FakeDeviceSignInRepository();
  final store = FakeSessionStore();
  final clock = FakeClock();
  late final ProviderContainer container;
  final states = <SignInState>[];

  ProviderSubscription<SignInState> listen() => container.listen(
    signInControllerProvider,
    (_, next) => states.add(next),
    fireImmediately: true,
  );
}

Matcher _failedWith(SignInFailure failure) =>
    isA<SignInFailed>().having((s) => s.failure, 'failure', failure);

void main() {
  test('should show the code while waiting for the user', () async {
    final harness = _Harness()..listen();

    await pumpEventQueue();

    expect(harness.states.first, isA<SignInLoading>());
    expect(
      harness.states[1],
      isA<SignInWaiting>().having(
        (s) => s.authorization.userCode,
        'userCode',
        'ABCD-EFGH',
      ),
    );
  });

  test('should sign the account in once the code is validated', () async {
    final harness = _Harness();
    harness.repository.pollResults.add(Success(PollGranted(testTokens)));
    harness.listen();

    await pumpEventQueue();

    expect(
      harness.container.read(authStateProvider),
      Authenticated(testAccount),
    );
    expect(harness.store.stored?.account, testAccount);
  });

  test('should explain the failure when no code can be obtained', () async {
    final harness = _Harness();
    harness.repository.code = const Err(SignInFailure.network);
    harness.listen();

    await pumpEventQueue();

    expect(harness.states.last, _failedWith(SignInFailure.network));
  });

  test('should explain the failure when the code expires', () async {
    final harness = _Harness()..listen();

    await pumpEventQueue();

    expect(harness.states.last, _failedWith(SignInFailure.expired));
  });

  test('should explain the failure when the account has no channel', () async {
    final harness = _Harness();
    harness.repository.pollResults.add(Success(PollGranted(testTokens)));
    harness.repository.account = const Err(SignInFailure.noChannel);
    harness.listen();

    await pumpEventQueue();

    expect(harness.states.last, _failedWith(SignInFailure.noChannel));
    expect(harness.store.stored, isNull);
  });

  test('should request a new code when asked', () async {
    final harness = _Harness()..listen();
    await pumpEventQueue();
    harness.states.clear();

    harness.container.read(signInControllerProvider.notifier).restart();
    await pumpEventQueue();

    expect(harness.states.first, isA<SignInLoading>());
    expect(harness.states[1], isA<SignInWaiting>());
  });

  test('should stop polling once the page is left', () async {
    final gate = Completer<void>();
    final harness = _Harness(delay: (_) => gate.future);
    final subscription = harness.listen();
    await pumpEventQueue();

    subscription.close();
    await pumpEventQueue();
    gate.complete();
    await pumpEventQueue();

    expect(harness.repository.polled, isEmpty);
  });
}
