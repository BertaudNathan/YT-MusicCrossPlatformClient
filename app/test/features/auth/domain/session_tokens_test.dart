import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';

final _now = DateTime.utc(2026, 12, 8, 10);

SessionTokens _valid({String? refreshToken = '1//refresh'}) =>
    SessionTokens.create(
      accessToken: 'ya29.access',
      refreshToken: refreshToken,
      expiresInSeconds: 3600,
      now: _now,
    ).fold((tokens) => tokens, (f) => throw StateError(f.code));

void main() {
  group('SessionTokens.create', () {
    test('should compute the access token expiry', () {
      final tokens = _valid();

      expect(tokens.accessToken, 'ya29.access');
      expect(tokens.refreshToken, '1//refresh');
      expect(tokens.expiresAt, _now.add(const Duration(hours: 1)));
    });

    test('should accept a missing refresh token', () {
      expect(_valid(refreshToken: null).refreshToken, isNull);
    });

    for (final (label, access, refresh, expiresIn) in [
      ('an empty access token', '', '1//refresh', 3600),
      ('an empty refresh token', 'ya29.access', '', 3600),
      ('a negative lifetime', 'ya29.access', '1//refresh', -1),
    ]) {
      test('should fail with $label', () {
        final result = SessionTokens.create(
          accessToken: access,
          refreshToken: refresh,
          expiresInSeconds: expiresIn,
          now: _now,
        );

        expect(result, isA<Err<SessionTokens, InvalidSessionTokensFailure>>());
      });
    }

    test('should expose a stable failure code', () {
      expect(
        const InvalidSessionTokensFailure().code,
        'invalid_session_tokens',
      );
    });
  });

  test('should rebuild tokens with a known expiry', () {
    final restored = SessionTokens.restore(
      accessToken: 'ya29.access',
      refreshToken: '1//refresh',
      expiresAt: _now,
    );

    expect(restored.fold((t) => t.expiresAt, (_) => null), _now);
  });

  test('should be equal when all values are equal', () {
    expect(_valid(), _valid());
    expect(_valid().hashCode, _valid().hashCode);
    expect(_valid(), isNot(_valid(refreshToken: null)));
  });

  test('should never reveal tokens in toString', () {
    expect(_valid().toString(), isNot(contains('ya29')));
    expect(_valid().toString(), isNot(contains('1//')));
  });

  group('needsRefreshAt', () {
    test('should keep a token valid for more than a minute', () {
      final now = _now.add(const Duration(minutes: 58));

      expect(_valid().needsRefreshAt(now), isFalse);
    });

    test('should renew a token in its last minute', () {
      final now = _now.add(const Duration(minutes: 59, seconds: 1));

      expect(_valid().needsRefreshAt(now), isTrue);
    });

    test('should renew an expired token', () {
      final now = _now.add(const Duration(hours: 2));

      expect(_valid().needsRefreshAt(now), isTrue);
    });
  });

  group('renewedBy', () {
    final later = _now.add(const Duration(hours: 1));
    SessionTokens fresh({String? refreshToken}) => SessionTokens.create(
      accessToken: 'ya29.fresh',
      refreshToken: refreshToken,
      expiresInSeconds: 3600,
      now: later,
    ).fold((tokens) => tokens, (f) => throw StateError(f.code));

    test('should keep the refresh token Google did not resend', () {
      final renewed = _valid().renewedBy(fresh());

      expect(renewed.accessToken, 'ya29.fresh');
      expect(renewed.refreshToken, '1//refresh');
      expect(renewed.expiresAt, later.add(const Duration(hours: 1)));
    });

    test('should adopt a new refresh token', () {
      final renewed = _valid().renewedBy(fresh(refreshToken: '1//new'));

      expect(renewed.refreshToken, '1//new');
    });
  });
}
