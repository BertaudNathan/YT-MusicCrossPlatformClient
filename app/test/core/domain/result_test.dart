import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

final class _TestFailure extends Failure {
  const new() : super('test_failure');
}

void main() {
  group('Result', () {
    test('should call onSuccess with the value when result is a success', () {
      const Result<int, _TestFailure> result = Success(42);

      final output = result.fold((value) => 'ok $value', (failure) => 'ko');

      expect(output, 'ok 42');
    });

    test('should call onFailure with the failure when result is an error', () {
      const Result<int, _TestFailure> result = Err(_TestFailure());

      final output = result.fold((value) => 'ok', (failure) => failure.code);

      expect(output, 'test_failure');
    });
  });
}
