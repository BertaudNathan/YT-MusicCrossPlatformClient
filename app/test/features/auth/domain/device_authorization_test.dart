import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';

final _now = DateTime.utc(2026, 12, 8, 10);

Result<DeviceAuthorization, InvalidDeviceAuthorizationFailure> _create({
  String deviceCode = 'AH-device',
  String userCode = 'ABCD-EFGH',
  String verificationUrl = 'https://www.google.com/device',
  int expiresInSeconds = 1800,
  int intervalSeconds = 5,
}) => DeviceAuthorization.create(
  deviceCode: deviceCode,
  userCode: userCode,
  verificationUrl: verificationUrl,
  expiresInSeconds: expiresInSeconds,
  intervalSeconds: intervalSeconds,
  now: _now,
);

DeviceAuthorization _valid() =>
    _create().fold((value) => value, (f) => throw StateError(f.code));

void main() {
  group('DeviceAuthorization.create', () {
    test('should compute the expiry and polling interval', () {
      final authorization = _valid();

      expect(authorization.deviceCode, 'AH-device');
      expect(authorization.userCode, 'ABCD-EFGH');
      expect(
        authorization.verificationUri,
        Uri.parse('https://www.google.com/device'),
      );
      expect(authorization.expiresAt, _now.add(const Duration(minutes: 30)));
      expect(authorization.interval, const Duration(seconds: 5));
    });

    test('should accept a Google subdomain', () {
      final result = _create(verificationUrl: 'https://accounts.google.com/x');

      expect(
        result,
        isA<Success<DeviceAuthorization, InvalidDeviceAuthorizationFailure>>(),
      );
    });

    for (final (label, result) in [
      ('an empty device code', _create(deviceCode: '')),
      ('an empty user code', _create(userCode: ' ')),
      ('a too long user code', _create(userCode: 'A' * 33)),
      ('a non-HTTPS URL', _create(verificationUrl: 'http://www.google.com/x')),
      ('a foreign host', _create(verificationUrl: 'https://evil.example/x')),
      (
        'a look-alike host',
        _create(verificationUrl: 'https://google.com.evil.example'),
      ),
      ('an invalid URL', _create(verificationUrl: 'https://[')),
      ('a null expiry', _create(expiresInSeconds: 0)),
      ('a null interval', _create(intervalSeconds: 0)),
    ]) {
      test('should fail with $label', () {
        expect(
          result,
          isA<Err<DeviceAuthorization, InvalidDeviceAuthorizationFailure>>(),
        );
      });
    }

    test('should expose a stable failure code', () {
      expect(
        const InvalidDeviceAuthorizationFailure().code,
        'invalid_device_authorization',
      );
    });
  });

  test('should tell whether the code has expired', () {
    final authorization = _valid();

    expect(
      authorization.isExpiredAt(_now.add(const Duration(minutes: 29))),
      isFalse,
    );
    expect(
      authorization.isExpiredAt(_now.add(const Duration(minutes: 30))),
      isTrue,
    );
  });

  test('should spell the user code for screen readers', () {
    expect(_valid().spokenUserCode, 'A B C D - E F G H');
  });

  test('should never reveal the device code in toString', () {
    expect(_valid().toString(), isNot(contains('AH-device')));
  });
}
