import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_rating_sender.dart';

import '../../auth/application/auth_fakes.dart';
import '../../search/infrastructure/fake_server.dart';

PendingChange _change(String payload) => PendingChange(
  id: 'x',
  operation: 'track.rating',
  target: '5NV6Rdv1a3I',
  payload: payload,
  createdAt: testNow,
);

const _like = '{"liked":true,"track":{"videoId":"5NV6Rdv1a3I","title":"G"}}';
const _unlike = '{"liked":false,"track":{"videoId":"5NV6Rdv1a3I","title":"G"}}';

void main() {
  test('should like with PUT and unlike with DELETE', () async {
    final server = FakeServer(204, '');
    final sender = HttpRatingSender(dioOn(server));

    expect(await sender.send(_change(_like)), SendOutcome.sent);
    expect(await sender.send(_change(_unlike)), SendOutcome.sent);

    expect(
      [for (final r in server.requests) '${r.method} ${r.path}'],
      [
        'PUT /v1/library/liked-tracks/5NV6Rdv1a3I',
        'DELETE /v1/library/liked-tracks/5NV6Rdv1a3I',
      ],
    );
  });

  test('should reject an unreadable change without sending it', () async {
    final server = FakeServer(204, '');

    final outcome = await HttpRatingSender(dioOn(server)).send(_change('{}'));

    expect(outcome, SendOutcome.rejected);
    expect(server.requests, isEmpty);
  });

  for (final (status, outcome) in [
    (404, SendOutcome.rejected),
    (422, SendOutcome.rejected),
    (401, SendOutcome.signedOut),
    (429, SendOutcome.retryLater),
    (502, SendOutcome.retryLater),
    (500, SendOutcome.retryLater),
  ]) {
    test('should treat HTTP $status as $outcome', () async {
      final sender = HttpRatingSender(dioOn(FakeServer(status)));

      expect(await sender.send(_change(_like)), outcome);
    });
  }

  test('should try again later without network', () async {
    final server = FakeServer.failing(DioExceptionType.connectionError);

    expect(
      await HttpRatingSender(dioOn(server)).send(_change(_like)),
      SendOutcome.retryLater,
    );
  });

  test('should wait for the session when there is no valid token', () async {
    final server = FakeServer.failing(const SessionFailure());

    expect(
      await HttpRatingSender(dioOn(server)).send(_change(_like)),
      SendOutcome.signedOut,
    );
  });
}
