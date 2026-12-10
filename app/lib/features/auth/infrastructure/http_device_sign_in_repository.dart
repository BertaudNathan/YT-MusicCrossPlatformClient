import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';
import 'package:ytmusic_client/features/auth/domain/device_sign_in_repository.dart';
import 'package:ytmusic_client/features/auth/domain/poll_result.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

typedef _Json = Map<String, Object?>;
typedef _Outcome<T> = Result<T, SignInFailure>;

/// Connexion par code via les routes `/v1/auth/*` et `/v1/me` du serveur.
///
/// Les réponses sont validées comme toute entrée externe ; les jetons ne
/// passent que dans le corps ou l'en-tête `Authorization`, jamais dans l'URL.
final class HttpDeviceSignInRepository implements DeviceSignInRepository {
  const new(this._dio, this._clock);

  final Dio _dio;
  final Clock _clock;

  @override
  Future<Result<DeviceAuthorization, SignInFailure>> requestCode() =>
      _send(() => _dio.post<_Json>('/v1/auth/device-code'), _authorization);

  @override
  Future<Result<PollResult, SignInFailure>> poll(
    DeviceAuthorization authorization,
  ) => _send(
    () => _dio.post<_Json>(
      '/v1/auth/token',
      data: {'deviceCode': authorization.deviceCode},
    ),
    _pollResult,
  );

  @override
  Future<Result<Account, SignInFailure>> fetchAccount(SessionTokens tokens) =>
      _send(
        () => _dio.get<_Json>(
          '/v1/me',
          options: Options(
            headers: {'Authorization': 'Bearer ${tokens.accessToken}'},
          ),
        ),
        _account,
      );

  Future<_Outcome<T>> _send<T>(
    Future<Response<_Json>> Function() request,
    _Outcome<T> Function(_Json json) parse,
  ) async {
    try {
      final data = (await request()).data;
      return data == null ? const Err(SignInFailure.unexpected) : parse(data);
    } on DioException catch (error) {
      return Err(_failureOf(error));
    }
  }

  _Outcome<DeviceAuthorization> _authorization(_Json json) {
    if (json case {
      'deviceCode': final String deviceCode,
      'userCode': final String userCode,
      'verificationUrl': final String verificationUrl,
      'expiresIn': final int expiresIn,
      'interval': final int interval,
    }) {
      return DeviceAuthorization.create(
        deviceCode: deviceCode,
        userCode: userCode,
        verificationUrl: verificationUrl,
        expiresInSeconds: expiresIn,
        intervalSeconds: interval,
        now: _clock.now(),
      ).fold(Success.new, (_) => const Err(SignInFailure.unexpected));
    }
    return const Err(SignInFailure.unexpected);
  }

  _Outcome<PollResult> _pollResult(_Json json) => switch (json) {
    {'status': 'pending'} => const Success(PollPending()),
    {'status': 'slow_down'} => const Success(PollSlowDown()),
    {'status': 'denied'} => const Err(SignInFailure.denied),
    {'status': 'expired'} => const Err(SignInFailure.expired),
    {'status': 'granted', 'tokens': final _Json tokens} => _granted(tokens),
    _ => const Err(SignInFailure.unexpected),
  };

  _Outcome<PollResult> _granted(_Json json) {
    if (json case {
      'accessToken': final String accessToken,
      'expiresIn': final int expiresIn,
      'refreshToken': final String? refreshToken,
    }) {
      return SessionTokens.create(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresInSeconds: expiresIn,
        now: _clock.now(),
      ).fold((tokens) => Success(PollGranted(tokens)), _unexpected);
    }
    return const Err(SignInFailure.unexpected);
  }

  _Outcome<Account> _account(_Json json) {
    if (json case {'channelId': final String id, 'name': final String name}) {
      final accountId = AccountId.create(id).fold((v) => v, (_) => null);
      final accountName = AccountName.create(name).fold((v) => v, (_) => null);
      if (accountId != null && accountName != null) {
        return Success(Account(id: accountId, name: accountName));
      }
    }
    return const Err(SignInFailure.unexpected);
  }
}

_Outcome<T> _unexpected<T>(Object _) => const Err(SignInFailure.unexpected);

SignInFailure _failureOf(DioException error) {
  return switch ((error.type, error.response?.statusCode)) {
    (DioExceptionType.badResponse, 409) => SignInFailure.noChannel,
    (DioExceptionType.badResponse, 502 || 503) => SignInFailure.unavailable,
    (DioExceptionType.badResponse, _) => SignInFailure.unexpected,
    (DioExceptionType.cancel || DioExceptionType.unknown, _) =>
      SignInFailure.unexpected,
    _ => SignInFailure.network,
  };
}
