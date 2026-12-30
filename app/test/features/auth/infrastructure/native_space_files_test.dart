import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/infrastructure/native_space_files.dart';

SpaceId _id(String byte) =>
    SpaceId.create(byte * 32).fold((v) => v, (f) => throw StateError(f.code));

final SpaceId _lea = _id('a1');
final SpaceId _sam = _id('b2');

void main() {
  late Directory root;
  late NativeSpaceFiles files;

  setUp(() {
    root = Directory.systemTemp.createTempSync('space_files_test');
    files = NativeSpaceFiles(root);
  });

  tearDown(() => root.deleteSync(recursive: true));

  Directory folderOf(SpaceId id) =>
      Directory('${root.path}/spaces/${id.value}');

  void fill(SpaceId id, Map<String, int> sizes) {
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      File('${folderOf(id).path}/$name')
        ..createSync(recursive: true)
        ..writeAsBytesSync(List.filled(size, 0));
    }
  }

  group('NativeSpaceFiles', () {
    test('should add up every file of the space, folders included', () async {
      fill(_lea, {'space.sqlite': 4096, 'downloads/a.enc': 1000});

      expect(await files.sizeOf(_lea), 5096);
    });

    test('should count nothing for a space without files', () async {
      expect(await files.sizeOf(_lea), 0);
    });

    test('should delete the whole folder of the space', () async {
      fill(_lea, {'space.sqlite': 10, 'downloads/a.enc': 10});

      final result = await files.delete(_lea);

      expect(result.fold((id) => id, (_) => null), _lea);
      expect(folderOf(_lea).existsSync(), isFalse);
    });

    test("should leave the other accounts' spaces alone", () async {
      fill(_lea, {'space.sqlite': 10});
      fill(_sam, {'space.sqlite': 20});

      await files.delete(_lea);

      expect(await files.sizeOf(_sam), 20);
    });

    test('should accept deleting a space that has no files', () async {
      final result = await files.delete(_lea);

      expect(result.fold((id) => id, (_) => null), _lea);
    });

    test('should list the spaces with their last use', () async {
      fill(_lea, {'space.sqlite': 10, 'downloads/a.enc': 10});
      fill(_sam, {'downloads/a.enc': 10});
      final used = DateTime(2024, 3, 12);
      File('${folderOf(_lea).path}/space.sqlite').setLastModifiedSync(used);
      Directory('${root.path}/spaces/notes').createSync();
      File('${root.path}/spaces/${'c3' * 32}').createSync();

      final spaces = {
        for (final space in await files.list()) space.id: space.lastUsedAt,
      };

      expect(spaces.keys, unorderedEquals([_lea, _sam]));
      expect(spaces[_lea], used);
      expect(spaces[_sam]!.isAfter(used), isTrue);
    });

    test('should list nothing before the first space', () async {
      expect(await files.list(), isEmpty);
    });

    test('should count nothing when the folder cannot exist', () async {
      final blocked = File('${root.path}/blocked')..writeAsStringSync('');

      expect(await NativeSpaceFiles(Directory(blocked.path)).sizeOf(_lea), 0);
    });
  });
}
