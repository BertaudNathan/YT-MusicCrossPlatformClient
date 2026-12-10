import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';

AccountId _valid(String raw) =>
    AccountId.create(raw).fold((id) => id, (f) => throw StateError(f.code));

void main() {
  group('AccountId.create', () {
    test('should succeed when the identifier is well formed', () {
      final result = AccountId.create('108234567890123456789');

      expect(result, isA<Success<AccountId, InvalidAccountIdFailure>>());
    });

    test('should trim surrounding whitespace', () {
      expect(_valid('  abc-123  ').value, 'abc-123');
    });

    for (final (label, raw) in [
      ('empty', ''),
      ('blank', '   '),
      ('containing a space', 'abc def'),
      ('containing a line break', 'abc\n123'),
      ('longer than 255 chars', 'a' * 256),
    ]) {
      test('should fail when the identifier is $label', () {
        final result = AccountId.create(raw);

        expect(result, isA<Err<AccountId, InvalidAccountIdFailure>>());
      });
    }

    test('should expose a stable failure code', () {
      expect(const InvalidAccountIdFailure().code, 'invalid_account_id');
    });
  });

  group('AccountId value semantics', () {
    test('should be equal when values are equal', () {
      expect(_valid('abc'), _valid('abc'));
      expect(_valid('abc').hashCode, _valid('abc').hashCode);
    });

    test('should differ when values differ', () {
      expect(_valid('abc'), isNot(_valid('abd')));
    });

    test('should never reveal the identifier in toString', () {
      expect(_valid('secret-id').toString(), isNot(contains('secret-id')));
    });
  });
}
