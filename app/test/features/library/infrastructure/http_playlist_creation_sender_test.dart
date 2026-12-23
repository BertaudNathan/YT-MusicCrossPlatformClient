import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_creation_sender.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_creations.dart';

import '../../auth/application/auth_fakes.dart';
import '../../search/infrastructure/fake_server.dart';
import '../playlist_samples.dart';

const _key = '3f6c2b9e-8a1d-4c5e-9b7a-2d4e6f8a0b1c';
const _created =
    '{"playlistId":"PLGfGJFH5ltY8xQ3","title":"Road trip","trackCount":0, '
    '"visibility":"unlisted","artwork":null}';

/// Faux serveur qui donne chaque réponse à son tour, et garde les corps.
final class _Server implements HttpClientAdapter {
  new(this._answers);

  final List<(int, String)> _answers;
  final requests = <RequestOptions>[];
  final bodies = <Uint8List>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final chunks = await requestStream?.toList() ?? const [];
    bodies.add(Uint8List.fromList([for (final c in chunks) ...c]));
    final (status, body) = _answers.removeAt(0);
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<PendingChange> _change(PlaylistDraft draft) async {
  final outbox = MemoryOutbox();
  await OutboxPlaylistCreations(
    outbox,
    FakeClock(),
    newKey: () => _key,
  ).create(draft);
  return (await outbox.pending()).single;
}

typedef _Sent = ({
  SendOutcome outcome,
  _Server server,
  MemoryKeptLibrary kept,
  MemoryKeptPlaylistImages images,
});

Future<_Sent> _send(
  List<(int, String)> answers, {
  bool withImage = false,
}) async {
  final server = _Server(answers);
  final kept = MemoryKeptLibrary();
  final images = MemoryKeptPlaylistImages();
  await kept.keep(Library(syncedAt: testNow));
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = server;
  final change = await _change(sampleDraft(withImage: withImage));
  final outcome = await HttpPlaylistCreationSender(
    dio,
    kept,
    images,
  ).send(change);
  return (outcome: outcome, server: server, kept: kept, images: images);
}

void main() {
  test('should create the playlist once, whatever the replays', () async {
    final (:outcome, :server, :kept, images: _) = await _send([
      (201, _created),
    ]);

    expect(outcome, SendOutcome.sent);
    final [request] = server.requests;
    expect('${request.method} ${request.path}', 'POST /v1/library/playlists');
    expect(request.headers['Idempotency-Key'], _key);
    expect(jsonDecode(utf8.decode(server.bodies.single)), {
      'title': 'Road trip',
      'description': 'For the car',
      'visibility': 'unlisted',
    });
    final library = await kept.watch().first;
    expect(
      [for (final p in library!.playlists) p.id.value],
      ['PLGfGJFH5ltY8xQ3'],
    );
  });

  test('should send the image of the new playlist', () async {
    final (:outcome, :server, kept: _, :images) = await _send([
      (201, _created),
      (204, ''),
    ], withImage: true);

    expect(outcome, SendOutcome.sent);
    final image = server.requests.last;
    expect(
      '${image.method} ${image.path}',
      'PUT /v1/playlists/PLGfGJFH5ltY8xQ3/image',
    );
    expect(image.contentType, 'image/png');
    expect(server.bodies.last, samplePng);
    final kept = await images.watch().first;
    expect([for (final id in kept.keys) id.value], ['PLGfGJFH5ltY8xQ3']);
  });

  test('should keep the playlist when its image is refused', () async {
    final (:outcome, server: _, :kept, :images) = await _send([
      (201, _created),
      (409, '{"code":"image_refused"}'),
    ], withImage: true);

    expect(outcome, SendOutcome.sent);
    expect((await kept.watch().first)!.playlists, hasLength(1));
    expect((await images.watch().first).values.single.bytes, samplePng);
  });

  test('should try the image again later, the key avoiding a twin', () async {
    final (:outcome, server: _, kept: _, :images) = await _send([
      (201, _created),
      (502, '{}'),
    ], withImage: true);

    expect(outcome, SendOutcome.retryLater);
    expect(await images.watch().first, hasLength(1));
  });

  for (final (status, expected) in [
    (409, SendOutcome.rejected),
    (422, SendOutcome.rejected),
    (401, SendOutcome.signedOut),
    (502, SendOutcome.retryLater),
    (201, SendOutcome.rejected),
  ]) {
    test('should answer $expected to a creation answered $status', () async {
      final body = status == 201 ? '{"playlistId":"x"}' : '{}';
      final (:outcome, server: _, :kept, :images) = await _send([
        (status, body),
      ], withImage: true);

      expect(outcome, expected);
      expect((await kept.watch().first)!.playlists, isEmpty);
      expect(await images.watch().first, isEmpty);
    });
  }

  test('should reject an unreadable creation without sending it', () async {
    final server = FakeServer(201, _created);
    final change = PendingChange(
      id: 'x',
      operation: 'playlist.create',
      target: _key,
      payload: '{}',
      createdAt: testNow,
    );

    final outcome = await HttpPlaylistCreationSender(
      dioOn(server),
      MemoryKeptLibrary(),
      MemoryKeptPlaylistImages(),
    ).send(change);

    expect(outcome, SendOutcome.rejected);
    expect(server.requests, isEmpty);
  });
}
