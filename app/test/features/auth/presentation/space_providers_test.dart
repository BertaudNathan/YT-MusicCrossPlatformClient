import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/secure_account_spaces.dart';
import 'package:ytmusic_client/features/auth/infrastructure/space_database_opener.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';

import '../application/auth_fakes.dart';
import '../application/space_fakes.dart';
import 'space_switch_harness.dart';

final class _TrackedDatabase extends SpaceDatabase {
  new(this.space) : super(NativeDatabase.memory());

  final AccountSpace space;
  bool closed = false;

  @override
  Future<void> close() {
    closed = true;
    return super.close();
  }
}

final class _Opener implements SpaceDatabaseOpener {
  final opened = <_TrackedDatabase>[];
  Completer<void>? gate;

  @override
  Future<Result<SpaceDatabase, SpaceFailure>> open(AccountSpace space) async {
    final db = _TrackedDatabase(space);
    opened.add(db);
    await gate?.future;
    return Success(db);
  }
}

final class _Auth extends AuthController {
  new(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;

  /// Change d'état, comme la connexion ou la déconnexion réelles.
  void become(AuthState next) {
    if (next != state) state = next;
  }
}

final class _Harness {
  new(AuthState initial, {SpaceFailure? failure}) {
    spaces.failure = failure;
    container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(() => _Auth(initial)),
        accountSpacesProvider.overrideWithValue(spaces),
        spaceDatabaseOpenerProvider.overrideWithValue(opener),
      ],
    );
    addTearDown(container.dispose);
    container.listen(openSpaceProvider, (_, _) {});
  }

  final spaces = FakeAccountSpaces();
  final opener = _Opener();
  late final ProviderContainer container;

  Future<Result<SpaceDatabase, SpaceFailure>?> space() =>
      container.read(openSpaceProvider.future);

  void become(AuthState next) =>
      (container.read(authStateProvider.notifier) as _Auth).become(next);
}

void main() {
  _readySpaceTests();

  group('openSpaceProvider', () {
    test('should open the space of the signed-in account', () async {
      final harness = _Harness(Authenticated(testAccount));

      final space = await harness.space();

      expect(space, isA<Success<SpaceDatabase, SpaceFailure>>());
      expect(harness.opener.opened.single.closed, isFalse);
    });

    for (final state in [const Unknown(), const Unauthenticated()]) {
      test('should open nothing when ${state.runtimeType}', () async {
        final harness = _Harness(state);

        expect(await harness.space(), isNull);
        expect(harness.opener.opened, isEmpty);
      });
    }

    test('should lock the space at sign-out', () async {
      final harness = _Harness(Authenticated(testAccount));
      await harness.space();

      harness.become(const Unauthenticated());
      await harness.space();

      expect(harness.opener.opened.single.closed, isTrue);
    });

    test('should lock the space when the session expires', () async {
      final harness = _Harness(Authenticated(testAccount));
      await harness.space();

      harness.become(SessionExpired(testAccount));
      await harness.space();

      expect(harness.opener.opened.single.closed, isTrue);
    });

    test('should switch spaces when another account signs in', () async {
      final harness = _Harness(Authenticated(testAccount));
      await harness.space();

      harness.become(Authenticated(otherAccount));
      await harness.space();

      final [lea, sam] = harness.opener.opened;
      expect(lea.closed, isTrue);
      expect(sam.closed, isFalse);
      expect(sam.space.id, isNot(lea.space.id));
    });

    test('should close a space that finishes opening after sign-out', () async {
      final harness = _Harness(Authenticated(testAccount));
      harness.opener.gate = Completer<void>();
      unawaited(harness.space());
      await pumpEventQueue();

      harness.become(const Unauthenticated());
      harness.opener.gate!.complete();
      await pumpEventQueue();

      expect(harness.opener.opened.single.closed, isTrue);
    });

    test('should report why the space did not open', () async {
      final harness = _Harness(
        Authenticated(testAccount),
        failure: SpaceFailure.storage,
      );

      final space = await harness.space();

      expect(space?.fold((_) => null, (f) => f), SpaceFailure.storage);
      expect(harness.opener.opened, isEmpty);
    });
  });
  test('should wire the secure spaces and the platform opener', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(accountSpacesProvider), isA<SecureAccountSpaces>());
    expect(
      container.read(spaceDatabaseOpenerProvider),
      isA<SpaceDatabaseOpener>(),
    );
  });
}

void _readySpaceTests() {
  group('readySpaceProvider', () {
    test('should give the space once it is open', () async {
      final switching = SpaceSwitch();
      final container = ProviderContainer(overrides: switching.overrides);
      addTearDown(container.dispose);
      container.listen(readySpaceProvider, (_, _) {});

      await pumpEventQueue();

      expect(container.read(readySpaceProvider).db, same(switching.db));
    });

    test('should not give the last space while the next one opens', () async {
      final switching = SpaceSwitch();
      final container = ProviderContainer(overrides: switching.overrides);
      addTearDown(container.dispose);
      container.listen(readySpaceProvider, (_, _) {});
      await pumpEventQueue();

      switching.switchAccount(container);
      await pumpEventQueue();

      expect(container.read(readySpaceProvider).db, isNull);
    });

    test('should give no space when it did not open', () async {
      final harness = _Harness(
        Authenticated(testAccount),
        failure: SpaceFailure.storage,
      );
      await harness.space();

      expect(harness.container.read(readySpaceProvider).db, isNull);
    });
  });
}
