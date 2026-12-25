import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/infrastructure/refreshing_edit_sender.dart';

import '../../auth/application/auth_fakes.dart';
import '../application/library_fakes.dart';
import '../library_samples.dart';

/// Envoi factice : note combien de synchronisations l'ont précédé.
final class _Sender implements ChangeSender {
  new(this.repository);

  final FakePlaylistRepository repository;
  final syncedBefore = <int>[];

  @override
  Future<SendOutcome> send(PendingChange change) async {
    syncedBefore.add(repository.synced.length);
    return SendOutcome.sent;
  }
}

PendingChange _deletionOf(String target) => PendingChange(
  id: 'x',
  operation: 'playlist.delete',
  target: target,
  payload: '{"title":"A"}',
  createdAt: testNow,
);

Future<List<int>> _send(
  FakePlaylistRepository repository, {
  String? target,
}) async {
  final sender = _Sender(repository);
  final outcome = await RefreshingEditSender(
    sender,
    repository,
  ).send(_deletionOf(target ?? running.id.value));
  expect(outcome, SendOutcome.sent);
  return sender.syncedBefore;
}

void main() {
  test('should refresh the open playlist before sending its change', () async {
    final repository = FakePlaylistRepository(
      kept: [samplePlaylist],
      next: Success(samplePlaylist),
    );

    expect(await _send(repository), [1]);
    expect(repository.synced, [running.id]);
    expect(repository.asked, [const Duration(minutes: 1)]);
  });

  test('should not refresh again a playlist synced just before', () async {
    final repository = FakePlaylistRepository(kept: [samplePlaylist])
      ..recent = true;

    expect(await _send(repository), [0]);
  });

  test('should not open a playlist the device does not keep', () async {
    expect(await _send(FakePlaylistRepository()), [0]);
  });

  test('should send the change even if the refresh fails', () async {
    final repository = FakePlaylistRepository(
      kept: [samplePlaylist],
      next: const Err(LibraryFailure.offline),
    );

    expect(await _send(repository), [1]);
  });

  test('should leave an unreadable change to the sender', () async {
    final repository = FakePlaylistRepository(kept: [samplePlaylist]);

    expect(await _send(repository, target: '?'), [0]);
  });
}
