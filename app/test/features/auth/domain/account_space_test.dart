import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';

final String _hex = 'a1' * 32;
final List<int> _bytes = List<int>.generate(32, (i) => i);

SpaceId _id(String raw) =>
    SpaceId.create(raw).fold((id) => id, (f) => throw StateError(f.code));

SpaceKey _key(List<int> bytes) =>
    SpaceKey.create(bytes).fold((key) => key, (f) => throw StateError(f.code));

SpaceFailure? _failure<T>(Result<T, SpaceFailure> result) =>
    result.fold((_) => null, (failure) => failure);

void main() {
  group('SpaceId.create', () {
    test('should accept 64 lowercase hexadecimal characters', () {
      expect(_id(_hex).value, _hex);
    });

    for (final (label, raw) in [
      ('empty', ''),
      ('too short', 'a1' * 31),
      ('too long', '${'a1' * 32}0'),
      ('upper case', 'A1' * 32),
      ('a path', '../${'a' * 61}'),
    ]) {
      test('should refuse an identifier $label', () {
        expect(_failure(SpaceId.create(raw)), SpaceFailure.invalid);
      });
    }

    test('should compare by value', () {
      expect(_id(_hex), _id(_hex));
      expect(_id(_hex).hashCode, _id(_hex).hashCode);
    });
  });

  group('SpaceKey.create', () {
    test('should accept exactly 256 bits', () {
      expect(_key(_bytes).bytes, _bytes);
    });

    for (final length in [0, 16, 31, 33]) {
      test('should refuse $length bytes', () {
        expect(
          _failure(SpaceKey.create(List<int>.filled(length, 1))),
          SpaceFailure.invalid,
        );
      });
    }

    test('should not change when the source list changes', () {
      final source = List<int>.of(_bytes);
      final key = _key(source);

      source[0] = 255;

      expect(key.bytes.first, 0);
    });

    test('should give a passphrase safe inside a SQL string', () {
      final passphrase = _key(List<int>.filled(32, 255)).passphrase;

      expect(passphrase, matches(RegExp(r'^[A-Za-z0-9_-]+$')));
      expect(passphrase, hasLength(43));
    });

    test('should compare by value', () {
      expect(_key(_bytes), _key(List<int>.of(_bytes)));
      expect(_key(_bytes) == _key(List<int>.filled(32, 7)), isFalse);
    });

    test('should never reveal itself when printed', () {
      expect(_key(_bytes).toString(), 'SpaceKey(***)');
    });
  });

  group('AccountSpace', () {
    test('should compare by id and key', () {
      final space = AccountSpace(id: _id(_hex), key: _key(_bytes));
      final same = AccountSpace(id: _id(_hex), key: _key(List.of(_bytes)));

      expect(space, same);
      expect(space.hashCode, same.hashCode);
      expect(_key(_bytes).hashCode, _key(List.of(_bytes)).hashCode);
    });

    test('should show its id, which reveals nobody', () {
      expect(_id(_hex).toString(), 'SpaceId($_hex)');
    });

    test('should hide its key when printed', () {
      final space = AccountSpace(id: _id(_hex), key: _key(_bytes));

      expect(space.toString(), isNot(contains(_key(_bytes).passphrase)));
      expect(space.toString(), 'AccountSpace(***)');
    });
  });
}
