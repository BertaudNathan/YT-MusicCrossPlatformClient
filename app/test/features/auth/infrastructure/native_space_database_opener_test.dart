import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/native_space_database_opener.dart';

import '../application/auth_fakes.dart';

const _marker = 'PLAINTEXT-MARKER-0123456789';

AccountSpace _space(String idByte, int keyByte) => AccountSpace(
  id: SpaceId.create(idByte * 32)
      .fold((v) => v, (f) => throw StateError(f.code)),
  key: SpaceKey.create(List<int>.filled(32, keyByte))
      .fold((v) => v, (f) => throw StateError(f.code)),
);

final AccountSpace _lea = _space('a1', 1);
final AccountSpace _sam = _space('b2', 2);

void main() {
  late Directory root;
  late NativeSpaceDatabaseOpener opener;

  setUp(() {
    root = Directory.systemTemp.createTempSync('spaces_test');
    opener = NativeSpaceDatabaseOpener(root: root, clock: FakeClock());
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<SpaceDatabase> open(AccountSpace space) async =>
      (await opener.open(space))
          .fold<SpaceDatabase>((db) => db, (f) => throw StateError(f.code));

  Future<SpaceFailure?> failureOf(AccountSpace space) async =>
      (await opener.open(space)).fold<SpaceFailure?>((db) {
        addTearDown(db.close);
        return null;
      }, (f) => f);

  File fileOf(AccountSpace space) =>
      File('${root.path}/spaces/${space.id.value}/space.sqlite');

  group('NativeSpaceDatabaseOpener', () {
    test('should keep each space in its own folder, named by its id', () async {
      await (await open(_lea)).close();

      expect(fileOf(_lea).existsSync(), isTrue);
    });

    test('should note when the space was opened', () async {
      final db = await open(_lea);
      addTearDown(db.close);

      expect(await db.lastOpenedAt(), FakeClock().now().toUtc());
    });

    test('should never write readable data to disk', () async {
      final db = await open(_lea);
      await db
          .into(db.spaceSettings)
          .insert(SpaceSettingsCompanion.insert(name: 'probe', value: _marker));
      await db.close();

      final raw = String.fromCharCodes(fileOf(_lea).readAsBytesSync());
      expect(raw, isNot(contains(_marker)));
      expect(raw, isNot(contains('SQLite format 3')));
    });

    test('should find the data again with the same key', () async {
      final first = await open(_lea);
      await first
          .into(first.spaceSettings)
          .insert(SpaceSettingsCompanion.insert(name: 'probe', value: _marker));
      await first.close();

      final again = await open(_lea);
      addTearDown(again.close);
      final rows = await again.select(again.spaceSettings).get();

      expect(rows.map((row) => row.value), contains(_marker));
    });

    test('should refuse to open a space with another key', () async {
      await (await open(_lea)).close();
      final thief = AccountSpace(id: _lea.id, key: _sam.key);

      expect(await failureOf(thief), SpaceFailure.unreadable);
    });

    test("should not show one account's data to another", () async {
      final lea = await open(_lea);
      await lea
          .into(lea.spaceSettings)
          .insert(SpaceSettingsCompanion.insert(name: 'probe', value: _marker));
      await lea.close();

      final sam = await open(_sam);
      addTearDown(sam.close);
      final rows = await sam.select(sam.spaceSettings).get();

      expect(rows.map((row) => row.value), isNot(contains(_marker)));
      expect(fileOf(_sam).path, isNot(fileOf(_lea).path));
    });

    test('should refuse to open anything without encryption', () async {
      final plain = NativeSpaceDatabaseOpener(
        root: root,
        clock: FakeClock(),
        hasCipher: () => false,
      );

      final result = await plain.open(_lea);

      expect(result.fold((_) => null, (f) => f), SpaceFailure.unencrypted);
      expect(fileOf(_lea).existsSync(), isFalse);
    });

    test(
      'should report a storage failure when the folder cannot exist',
      () async {
        final blocked = File('${root.path}/blocked')..writeAsStringSync('');
        final onAFile = NativeSpaceDatabaseOpener(
          root: Directory(blocked.path),
          clock: FakeClock(),
        );

        final result = await onAFile.open(_lea);

        expect(result.fold((_) => null, (f) => f), SpaceFailure.storage);
      },
    );

    test('should detect the encrypting SQLite library of the app', () {
      expect(sqliteHasCipher(), isTrue);
    });
  });
}
