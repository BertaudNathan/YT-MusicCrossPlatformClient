import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_edit_sender.dart';
import 'package:ytmusic_client/features/library/infrastructure/playlist_draft_payload.dart';

import '../../auth/application/auth_fakes.dart';
import '../library_samples.dart';
import '../playlist_samples.dart';
import 'sequenced_server.dart';

PendingChange _change(String operation, String payload) => PendingChange(
  id: 'x',
  operation: operation,
  target: running.id.value,
  payload: payload,
  createdAt: testNow,
);

PendingChange _update(PlaylistDraft draft) =>
    _change(playlistUpdateOperation, playlistDraftPayload(draft));

final PendingChange _deletion = _change(
  playlistDeletionOperation,
  '{"title":"Pour courir"}',
);

typedef _Sent = ({SendOutcome outcome, SequencedServer server});

Future<_Sent> _send(PendingChange change, List<(int, String)> answers) async {
  final server = SequencedServer(answers);
  final outcome = await HttpPlaylistEditSender(server.dio()).send(change);
  return (outcome: outcome, server: server);
}

void main() {
  test('should send the update whole', () async {
    final (:outcome, :server) = await _send(_update(sampleDraft()), [
      (204, ''),
    ]);

    expect(outcome, SendOutcome.sent);
    final [request] = server.requests;
    expect(
      '${request.method} ${request.path}',
      'PUT /v1/playlists/PLGfGJFH5ltY8',
    );
    expect(jsonDecode(utf8.decode(server.bodies.single)), {
      'title': 'Road trip',
      'description': 'For the car',
      'visibility': 'unlisted',
    });
  });

  test('should send the new image after the update', () async {
    final (:outcome, :server) = await _send(
      _update(sampleDraft(withImage: true)),
      [(204, ''), (204, '')],
    );

    expect(outcome, SendOutcome.sent);
    final image = server.requests.last;
    expect(
      '${image.method} ${image.path}',
      'PUT /v1/playlists/PLGfGJFH5ltY8/image',
    );
    expect(server.bodies.last, samplePng);
  });

  for (final (status, expected) in [
    (409, SendOutcome.sent),
    (502, SendOutcome.retryLater),
  ]) {
    test('should answer $expected to an image answered $status', () async {
      final (:outcome, server: _) = await _send(
        _update(sampleDraft(withImage: true)),
        [(204, ''), (status, '{}')],
      );

      expect(outcome, expected);
    });
  }

  test('should delete the playlist', () async {
    final (:outcome, :server) = await _send(_deletion, [(204, '')]);

    expect(outcome, SendOutcome.sent);
    final [request] = server.requests;
    expect(
      '${request.method} ${request.path}',
      'DELETE /v1/playlists/PLGfGJFH5ltY8',
    );
  });

  for (final (status, updated, deleted) in [
    // Déjà supprimée : il n'y a plus rien à supprimer.
    (404, SendOutcome.rejected, SendOutcome.sent),
    (409, SendOutcome.rejected, SendOutcome.rejected),
    (401, SendOutcome.signedOut, SendOutcome.signedOut),
    (502, SendOutcome.retryLater, SendOutcome.retryLater),
  ]) {
    test('should say what an edit answered $status becomes', () async {
      final update = await _send(_update(sampleDraft()), [(status, '{}')]);
      final deletion = await _send(_deletion, [(status, '{}')]);

      expect(update.outcome, updated);
      expect(deletion.outcome, deleted);
    });
  }

  test('should reject an unreadable edit without sending it', () async {
    final (:outcome, :server) = await _send(
      _change(playlistUpdateOperation, '{}'),
      [],
    );

    expect(outcome, SendOutcome.rejected);
    expect(server.requests, isEmpty);
  });

  test('should add the track to the playlist', () async {
    final (:outcome, :server) = await _send(_addition, [(204, '')]);

    expect(outcome, SendOutcome.sent);
    final [request] = server.requests;
    expect(
      '${request.method} ${request.path}',
      'PUT /v1/playlists/PLGfGJFH5ltY8/tracks/dQw4w9WgXcQ',
    );
  });

  for (final (status, expected) in [
    (404, SendOutcome.rejected),
    (409, SendOutcome.rejected),
    (502, SendOutcome.retryLater),
  ]) {
    test('should answer $expected when an addition fails ($status)', () async {
      final (:outcome, server: _) = await _send(_addition, [(status, '{}')]);

      expect(outcome, expected);
    });
  }

  for (final (row, keep, query) in [
    (null, 0, ''),
    (null, 1, '?keep=1'),
    // La ligne suffit à dire quelle copie retirer.
    ('UEx1=', 1, '?itemId=UEx1%3D'),
  ]) {
    test('should remove row $row, or all but $keep copies', () async {
      final (:outcome, :server) = await _send(
        _trackChange(playlistRemovalOperation, '"keep":$keep', row: row),
        [(204, '')],
      );

      expect(outcome, SendOutcome.sent);
      final [request] = server.requests;
      expect(
        '${request.method} ${request.uri.path}'
            '${request.uri.hasQuery ? '?${request.uri.query}' : ''}',
        'DELETE /v1/playlists/PLGfGJFH5ltY8/tracks/dQw4w9WgXcQ$query',
      );
    });
  }

  for (final (row, after) in [
    (null, null),
    (null, {'videoId': '5NV6Rdv1a3I'}),
    ('UEx1', {'videoId': 'dQw4w9WgXcQ', 'itemId': 'UEx2'}),
  ]) {
    test('should move row $row after $after', () async {
      final (:outcome, :server) = await _send(
        _trackChange(
          playlistMoveOperation,
          '"after":${jsonEncode(after)}',
          row: row,
        ),
        [(204, '')],
      );

      expect(outcome, SendOutcome.sent);
      final [request] = server.requests;
      expect(
        '${request.method} ${request.path}',
        'PUT /v1/playlists/PLGfGJFH5ltY8/tracks/dQw4w9WgXcQ/position',
      );
      expect(jsonDecode(utf8.decode(server.bodies.single)), {
        'itemId': ?row,
        'after': after,
      });
    });
  }

  for (final (status, removed, moved) in [
    // Déjà retiré : il n'y a plus rien à retirer.
    (404, SendOutcome.sent, SendOutcome.rejected),
    (409, SendOutcome.rejected, SendOutcome.rejected),
    (502, SendOutcome.retryLater, SendOutcome.retryLater),
  ]) {
    test('should say what an arrangement answered $status becomes', () async {
      final removal = await _send(
        _trackChange(playlistRemovalOperation, '"keep":0'),
        [(status, '{}')],
      );
      final move = await _send(
        _trackChange(playlistMoveOperation, '"after":null'),
        [(status, '{}')],
      );

      expect((removal.outcome, move.outcome), (removed, moved));
    });
  }
}

PendingChange _trackChange(String operation, String detail, {String? row}) =>
    PendingChange(
      id: 'x',
      operation: operation,
      target: '${running.id.value}/dQw4w9WgXcQ',
      payload:
          '{"playlist":"Pour courir", '
          '"track":{"videoId":"dQw4w9WgXcQ","title":"Never", '
          '"itemId":${jsonEncode(row)}}, $detail}',
      createdAt: testNow,
    );

final _addition = PendingChange(
  id: 'x',
  operation: playlistAdditionOperation,
  target: '${running.id.value}/dQw4w9WgXcQ',
  payload:
      '{"playlist":"Pour courir", '
      '"track":{"videoId":"dQw4w9WgXcQ","title":"Never"}}',
  createdAt: testNow,
);
