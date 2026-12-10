import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/application/erase_account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

import 'auth_fakes.dart';
import 'space_fakes.dart';

void main() {
  late List<String> journal;
  late FakeAccountSpaces spaces;
  late FakeSpaceFiles files;
  late EraseAccountSpace erase;

  setUp(() {
    journal = [];
    spaces = FakeAccountSpaces(journal);
    files = FakeSpaceFiles(journal);
    erase = EraseAccountSpace(spaces, files);
  });

  final lea = fakeSpaceOf(testAccount.id).id;

  group('EraseAccountSpace', () {
    test('should forget the key before deleting the files', () async {
      files.sizes[lea] = 4096;

      final result = await erase(testAccount.id);

      expect(result.fold((id) => id, (_) => null), lea);
      expect(journal, ['forget', 'delete']);
      expect(spaces.forgotten, [lea]);
      expect(files.sizes, isEmpty);
    });

    test('should keep the files when the key cannot be forgotten', () async {
      spaces.failure = SpaceFailure.storage;
      files.sizes[lea] = 4096;

      final result = await erase(testAccount.id);

      expect(result.fold((_) => null, (f) => f), SpaceFailure.storage);
      expect(journal, isNot(contains('delete')));
    });

    test('should report files that could not be deleted', () async {
      files.failure = SpaceFailure.storage;

      final result = await erase(testAccount.id);

      expect(result.fold((_) => null, (f) => f), SpaceFailure.storage);
      expect(spaces.forgotten, [lea]);
    });
  });

  group('MeasureAccountSpace', () {
    test('should give the size of the account space', () async {
      files.sizes[lea] = 12345;

      expect(await MeasureAccountSpace(spaces, files)(testAccount.id), 12345);
    });

    test('should give no size where no space is kept', () async {
      files.unsupported = true;

      expect(await MeasureAccountSpace(spaces, files)(testAccount.id), isNull);
    });

    test('should give no size when the space is out of reach', () async {
      spaces.failure = SpaceFailure.storage;

      expect(await MeasureAccountSpace(spaces, files)(testAccount.id), isNull);
    });
  });
}
