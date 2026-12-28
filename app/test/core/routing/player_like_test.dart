import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_repository.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

import '../../features/player/player_fakes.dart';
import 'router_harness.dart';

// « J'aime » du lecteur plein écran (US-LIBRARY-02).

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

/// Touche [target] et laisse finir l'écriture de la note et son envoi.
Future<void> _tapAndWait(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  // Le flux de la bibliothèque gardée avance hors du temps simulé.
  for (var step = 0; step < 5; step++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Bibliothèque factice : aucune gardée ; la synchroniser renvoie [synced].
final class _Library implements LibraryRepository {
  new(this.synced);

  final Library synced;
  int syncs = 0;

  @override
  Stream<Library?> watch() => Stream.value(null);

  @override
  Future<Result<Library, LibraryFailure>> sync() async {
    syncs++;
    return Success(synced);
  }
}

/// Envoi factice : chaque modification arrive au compte.
final class _Sent implements ChangeSender {
  final targets = <String>[];

  @override
  Future<SendOutcome> send(PendingChange change) async {
    targets.add(change.target);
    return SendOutcome.sent;
  }
}

void main() {
  group('Full player like', () {
    testWidgets('should sync the library after a first like', (tester) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          changeSendersProvider.overrideWithValue({'track.rating': _Sent()}),
          libraryRepositoryProvider.overrideWithValue(
            _Library(Library(syncedAt: DateTime.utc(2026, 12, 15))),
          ),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
      ], 0);
      await openDeepLink(tester, container, AppRoutes.player);
      await tester.pumpAndSettle();

      await _tapAndWait(tester, find.byTooltip('Like'));

      final library = container.read(libraryRepositoryProvider) as _Library;
      expect(library.syncs, 1);
    });

    testWidgets('should like the track playing, then send it', (tester) async {
      final sent = _Sent();
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          changeSendersProvider.overrideWithValue({'track.rating': sent}),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
      ], 0);
      await openDeepLink(tester, container, AppRoutes.player);
      await tester.pumpAndSettle();
      // Une bibliothèque déjà synchronisée, sans titre aimé.
      await container
          .read(keptLibraryProvider)
          .keep(Library(syncedAt: DateTime.utc(2026, 12, 15)));
      await tester.pumpAndSettle();
      final like = find.ancestor(
        of: find.byTooltip('Like'),
        matching: find.byType(IconButton),
      );
      expect(tester.widget<IconButton>(like).isSelected, isFalse);

      await _tapAndWait(tester, like);

      expect(tester.widget<IconButton>(like).isSelected, isTrue);
      expect(sent.targets, ['one________']);
      expect(container.read(likedTrackIdsProvider), hasLength(1));

      await _tapAndWait(tester, like);

      expect(tester.widget<IconButton>(like).isSelected, isFalse);
      expect(sent.targets, ['one________', 'one________']);
    });
  });
}
