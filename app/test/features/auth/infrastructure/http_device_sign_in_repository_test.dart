import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/poll_result.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_device_sign_in_repository.dart';

import '../application/auth_fakes.dart';

/// Faux serveur : renvoie [status] et [body], ou lève [error].
final class _FakeAdapter implements HttpClientAdapter {
  new(this.status, this.body, {this.error});

  final int status;
  final Object body;
  final DioExceptionType? error;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (error case final type?) {
      throw DioException(requestOptions: options, type: type);
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(HttpDeviceSignInRepository, _FakeAdapter) _repository(
  int status,
  Object body, {
  DioExceptionType? error,
}) {
  final adapter = _FakeAdapter(status, body, error: error);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  return (HttpDeviceSignInRepository(dio, FakeClock()), adapter);
}

T? _value<T>(Result<T, SignInFailure> result) =>
    result.fold((value) => value, (_) => null);

SignInFailure? _failure<T>(Result<T, SignInFailure> result) =>
    result.fold((_) => null, (failure) => failure);

const Map<String, Object> _code = {
  'deviceCode': 'AH-device',
  'userCode': 'ABCD-EFGH',
  'verificationUrl': 'https://www.google.com/device',
  'expiresIn': 60,
  'interval': 5,
};

void main() {
  group('requestCode', () {
    test('should ask the server for a code to display', () async {
      final (repository, adapter) = _repository(200, _code);

      final result = await repository.requestCode();

      expect(_value(result)?.userCode, 'ABCD-EFGH');
      expect(
        _value(result)?.expiresAt,
        testNow.add(const Duration(minutes: 1)),
      );
      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/v1/auth/device-code');
    });

    test('should refuse a code pointing outside Google', () async {
      final (repository, _) = _repository(200, {
        ..._code,
        'verificationUrl': 'https://evil.example/device',
      });

      expect(
        _failure(await repository.requestCode()),
        SignInFailure.unexpected,
      );
    });

    test('should refuse an answer with missing fields', () async {
      final (repository, _) = _repository(200, {'userCode': 'ABCD'});

      expect(
        _failure(await repository.requestCode()),
        SignInFailure.unexpected,
      );
    });
  });

  group('poll', () {
    test('should send the device code in the body', () async {
      final (repository, adapter) = _repository(200, {'status': 'pending'});

      final result = await repository.poll(testAuthorization);

      expect(_value(result), isA<PollPending>());
      expect(adapter.requests.single.path, '/v1/auth/token');
      expect(adapter.requests.single.data, {'deviceCode': 'AH-device'});
    });

    test('should return the tokens once granted', () async {
      final (repository, _) = _repository(200, {
        'status': 'granted',
        'tokens': {
          'accessToken': 'ya29.access',
          'expiresIn': 3600,
          'refreshToken': '1//refresh',
        },
      });

      final result = await repository.poll(testAuthorization);

      expect(_value(result), isA<PollGranted>());
      expect((_value(result)! as PollGranted).tokens, testTokens);
    });

    test('should refuse granted tokens that are invalid', () async {
      final (repository, _) = _repository(200, {
        'status': 'granted',
        'tokens': {'accessToken': '', 'expiresIn': 3600, 'refreshToken': null},
      });

      expect(
        _failure(await repository.poll(testAuthorization)),
        SignInFailure.unexpected,
      );
    });

    test('should ask to slow down when Google requests it', () async {
      final (repository, _) = _repository(200, {'status': 'slow_down'});

      final result = await repository.poll(testAuthorization);

      expect(_value(result), isA<PollSlowDown>());
    });

    test('should fail as denied when the user refuses', () async {
      final (repository, _) = _repository(200, {'status': 'denied'});

      expect(
        _failure(await repository.poll(testAuthorization)),
        SignInFailure.denied,
      );
    });

    test('should fail as expired when the code is over', () async {
      final (repository, _) = _repository(200, {'status': 'expired'});

      expect(
        _failure(await repository.poll(testAuthorization)),
        SignInFailure.expired,
      );
    });

    test('should refuse an unknown status', () async {
      final (repository, _) = _repository(200, {'status': 'granted'});

      expect(
        _failure(await repository.poll(testAuthorization)),
        SignInFailure.unexpected,
      );
    });
  });

  group('fetchAccount', () {
    test('should identify the account with the access token', () async {
      final (repository, adapter) = _repository(200, {
        'channelId': 'UC123',
        'name': 'Léa',
      });

      final result = await repository.fetchAccount(testTokens);

      expect(_value(result), testAccount);
      expect(adapter.requests.single.path, '/v1/me');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer ya29.access',
      );
    });

    test('should fail as no channel when the server answers 409', () async {
      final (repository, _) = _repository(409, {'detail': 'no_channel'});

      expect(
        _failure(await repository.fetchAccount(testTokens)),
        SignInFailure.noChannel,
      );
    });

    test('should refuse an invalid account', () async {
      final (repository, _) = _repository(200, {
        'channelId': 'U C',
        'name': 'Léa',
      });

      expect(
        _failure(await repository.fetchAccount(testTokens)),
        SignInFailure.unexpected,
      );
    });
  });

  group('errors', () {
    for (final (label, status, error, expected) in [
      ('offline', 0, DioExceptionType.connectionError, SignInFailure.network),
      ('a timeout', 0, DioExceptionType.receiveTimeout, SignInFailure.network),
      ('a Google outage', 502, null, SignInFailure.unavailable),
      ('a missing OAuth client', 503, null, SignInFailure.unavailable),
      ('an unexpected status', 418, null, SignInFailure.unexpected),
    ]) {
      test('should map $label', () async {
        final (repository, _) = _repository(status, {}, error: error);

        expect(_failure(await repository.requestCode()), expected);
      });
    }
  });
}
