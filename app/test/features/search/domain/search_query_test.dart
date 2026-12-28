import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

SearchQuery _valid(String raw) =>
    SearchQuery.create(raw).fold((q) => q, (f) => throw StateError(f.code));

void main() {
  group('SearchQuery.create', () {
    test('should trim the text', () {
      expect(_valid('  daft punk ').text, 'daft punk');
    });

    test('should accept 200 characters', () {
      expect(_valid('a' * 200).text, hasLength(200));
    });

    for (final (label, raw) in [
      ('empty', ''),
      ('blank', '   '),
      ('longer than 200 chars', 'a' * 201),
      ('containing a control character', 'daft\u0000punk'),
      ('containing a line break', 'daft\npunk'),
    ]) {
      test('should refuse a text $label', () {
        final result = SearchQuery.create(raw);

        expect(
          result,
          isA<Err<SearchQuery, SearchFailure>>().having(
            (e) => e.failure,
            'failure',
            SearchFailure.invalidQuery,
          ),
        );
      });
    }
  });

  group('SearchQuery value semantics', () {
    test('should be equal when the texts are equal', () {
      expect(_valid('Daft Punk'), _valid(' Daft Punk'));
      expect(_valid('Daft Punk').hashCode, _valid('Daft Punk ').hashCode);
    });

    test('should match another case-insensitively', () {
      expect(_valid('Daft Punk').sameAs(_valid('daft punk')), isTrue);
      expect(_valid('Daft Punk').sameAs(_valid('daft')), isFalse);
    });

    test('should never show its text in logs', () {
      expect(_valid('secret').toString(), isNot(contains('secret')));
    });
  });
}
