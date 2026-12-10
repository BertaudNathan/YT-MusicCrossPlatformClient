import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';

AccountId _id(String raw) =>
    AccountId.create(raw).fold((id) => id, (f) => throw StateError(f.code));

AccountName _name(String raw) =>
    AccountName.create(raw).fold((n) => n, (f) => throw StateError(f.code));

void main() {
  group('AccountName.create', () {
    test('should trim the name when it is valid', () {
      expect(_name('  Léa Martin ').value, 'Léa Martin');
    });

    for (final raw in ['', '   ', 'a' * 101]) {
      test('should fail when the name has ${raw.length} chars', () {
        final result = AccountName.create(raw);

        expect(result, isA<Err<AccountName, InvalidAccountNameFailure>>());
      });
    }

    test('should expose a stable failure code', () {
      expect(const InvalidAccountNameFailure().code, 'invalid_account_name');
    });

    test('should be equal when values are equal', () {
      expect(_name('Léa'), _name('Léa'));
      expect(_name('Léa').hashCode, _name('Léa').hashCode);
    });

    test('should differ when values differ', () {
      expect(_name('Léa'), isNot(_name('Tom')));
    });

    test('should never reveal the name in toString', () {
      expect(_name('Léa Martin').toString(), isNot(contains('Léa')));
    });
  });

  group('Account', () {
    test('should be equal when identifiers are equal, whatever the name', () {
      final before = Account(id: _id('abc'), name: _name('Léa'));
      final renamed = Account(id: _id('abc'), name: _name('Léa M.'));

      expect(before, renamed);
      expect(before.hashCode, renamed.hashCode);
    });

    test('should differ when identifiers differ', () {
      final first = Account(id: _id('abc'), name: _name('Léa'));
      final second = Account(id: _id('xyz'), name: _name('Léa'));

      expect(first, isNot(second));
    });

    test('should never reveal personal data in toString', () {
      final account = Account(id: _id('secret-id'), name: _name('Léa'));

      expect(account.toString(), isNot(contains('secret-id')));
      expect(account.toString(), isNot(contains('Léa')));
    });
  });
}
