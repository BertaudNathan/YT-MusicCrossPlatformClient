import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/application/await_device_sign_in.dart';
import 'package:ytmusic_client/features/auth/domain/poll_result.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

import 'auth_fakes.dart';

typedef _Outcome = Result<SessionTokens, SignInFailure>;

void main() {
  late FakeClock clock;
  late FakeDeviceSignInRepository repository;
  late AwaitDeviceSignIn awaitSignIn;

  setUp(() {
    clock = FakeClock();
    repository = FakeDeviceSignInRepository();
    awaitSignIn = AwaitDeviceSignIn(
      repository: repository,
      clock: clock,
      delay: clock.delay,
    );
  });

  Future<_Outcome> run({bool Function()? isCancelled}) =>
      awaitSignIn(testAuthorization, isCancelled: isCancelled ?? () => false);

  test('should return the tokens once the user has validated', () async {
    repository.pollResults.addAll([
      const Success(PollPending()),
      Success(PollGranted(testTokens)),
    ]);

    final outcome = await run();

    expect(outcome.fold((t) => t, (_) => null), testTokens);
    expect(repository.polled, ['AH-device', 'AH-device']);
  });

  test('should wait the interval given by Google between polls', () async {
    repository.pollResults.add(Success(PollGranted(testTokens)));

    await run();

    expect(clock.waits, [const Duration(seconds: 5)]);
  });

  test('should slow down by 5 seconds when Google asks to', () async {
    repository.pollResults.addAll([
      const Success(PollSlowDown()),
      Success(PollGranted(testTokens)),
    ]);

    await run();

    expect(clock.waits, [
      const Duration(seconds: 5),
      const Duration(seconds: 10),
    ]);
  });

  test('should keep waiting when the network drops for a moment', () async {
    repository.pollResults.addAll([
      const Err(SignInFailure.network),
      Success(PollGranted(testTokens)),
    ]);

    final outcome = await run();

    expect(outcome, isA<Success<SessionTokens, SignInFailure>>());
  });

  for (final failure in [SignInFailure.denied, SignInFailure.unavailable]) {
    test('should stop when Google answers ${failure.code}', () async {
      repository.pollResults.add(Err(failure));

      final outcome = await run();

      expect(outcome.fold((_) => null, (f) => f), failure);
    });
  }

  test('should stop with expired once the code lifetime is over', () async {
    final outcome = await run();

    expect(outcome.fold((_) => null, (f) => f), SignInFailure.expired);
    expect(repository.polled, hasLength(11));
  });

  test('should stop polling once cancelled', () async {
    var cancelled = false;
    repository.pollResults.add(const Success(PollPending()));

    final outcome = await run(
      isCancelled: () {
        final wasCancelled = cancelled;
        cancelled = true;
        return wasCancelled;
      },
    );

    expect(outcome.fold((_) => null, (f) => f), SignInFailure.cancelled);
    expect(repository.polled, hasLength(1));
  });
}
