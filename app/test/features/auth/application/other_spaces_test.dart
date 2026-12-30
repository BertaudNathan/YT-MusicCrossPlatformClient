import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/application/other_spaces.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

import 'auth_fakes.dart';
import 'space_fakes.dart';

final SpaceId _mine = fakeSpaceOf(testAccount.id).id;
final SpaceId _other = fakeSpaceOf(otherAccount.id).id;

final AccountId _third = AccountId.create('third-account-z')
    .fold((id) => id, (f) => throw StateError(f.code));

final class _Device {
  new() {
    files
      ..sizes[_mine] = 10
      ..sizes[_other] = 4096
      ..usedAt[_mine] = DateTime.utc(2020)
      ..usedAt[_other] = DateTime.utc(2024, 6, 15);
  }

  final journal = <String>[];
  late final spaces = FakeAccountSpaces(journal);
  late final files = FakeSpaceFiles(journal);
  AccountId? signedIn = testAccount.id;

  late final list = ListOtherSpaces(spaces, files, () => signedIn);
  late final erase = EraseOtherSpace(spaces, files, () => signedIn);
  late final purge = PurgeUnusedSpaces(spaces, files, erase);
}

void main() {
  _listTests();
  _eraseTests();
  _purgeTests();
}

void _listTests() => group('ListOtherSpaces', () {
  test('should give every space but the one in use', () async {
    final d = _Device();

    final [space] = await d.list();

    expect(space.id, _other);
    expect(space.bytes, 4096);
    expect(space.lastUsedAt, DateTime.utc(2024, 6, 15));
  });

  test('should give the last used first', () async {
    final d = _Device()..signedIn = _third;

    expect([for (final s in await d.list()) s.id], [_other, _mine]);
  });

  test('should give nothing when the one in use is unknown', () async {
    final locked = _Device()..spaces.failure = SpaceFailure.storage;
    final signedOut = _Device()..signedIn = null;

    expect(await locked.list(), isEmpty);
    expect(await signedOut.list(), isEmpty);
  });
});

void _eraseTests() => group('EraseOtherSpace', () {
  test('should forget the key, then delete the files', () async {
    final d = _Device();

    expect(await d.erase(_other), isTrue);

    expect(d.journal, ['forget', 'delete']);
    expect(d.files.sizes.keys, [_mine]);
  });

  test('should never erase the space in use', () async {
    final d = _Device();

    expect(await d.erase(_mine), isFalse);

    expect(d.journal, isEmpty);
  });

  test('should erase nothing once signed out', () async {
    final d = _Device()..signedIn = null;

    expect(await d.erase(_other), isFalse);

    expect(d.journal, isEmpty);
  });

  test('should tell when files remain', () async {
    final d = _Device()..files.failure = SpaceFailure.storage;

    expect(await d.erase(_other), isFalse);
  });
});

void _purgeTests() => group('PurgeUnusedSpaces', () {
  test('should try again next time when files remained', () async {
    final now = DateTime.utc(2025, 6, 16);
    final d = _Device()..spaces.years[_other] = 1;
    d.files.failure = SpaceFailure.storage;
    await d.purge(now);
    expect(d.files.sizes, contains(_other));

    // Ce qui reste vient d'être touché par la suppression manquée.
    d.files
      ..usedAt[_other] = now
      ..failure = null;
    await d.purge(now.add(const Duration(days: 1)));

    expect(d.files.sizes.keys, [_mine]);
    expect(d.spaces.years, isEmpty);
  });

  for (final (years, now, kept) in [
    (1, DateTime.utc(2025, 6, 14), true),
    (1, DateTime.utc(2025, 6, 16), false),
    (2, DateTime.utc(2026, 6, 14), true),
    (2, DateTime.utc(2026, 6, 16), false),
    // Durée inconnue : la plus longue.
    (null, DateTime.utc(2029, 6, 14), true),
    (null, DateTime.utc(2029, 6, 16), false),
  ]) {
    test('should ${kept ? 'keep' : 'erase'} a space kept for $years years '
        'on $now', () async {
      final d = _Device();
      if (years != null) d.spaces.years[_other] = years;

      await d.purge(now);

      expect(d.files.sizes.containsKey(_other), kept);
      expect(d.files.sizes.containsKey(_mine), isTrue);
    });
  }
});
