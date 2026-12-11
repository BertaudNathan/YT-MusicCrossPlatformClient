import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_resume_store.dart';
import 'package:ytmusic_client/features/player/presentation/playback_resume.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

import '../../features/player/player_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

/// Accueil, « one » puis « two » dans la file, et le lecteur plein écran.
Future<ProviderContainer> _playing(WidgetTester tester) async {
  final container = await pumpApp(tester, Authenticated(_account));
  await openDeepLink(tester, container, AppRoutes.home);
  await container.read(playerControllerProvider.notifier).playAll([
    trackOf('one'),
    trackOf('two'),
  ], 0);
  await tester.pumpAndSettle();
  await tester.tap(find.text('one'));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  group('Full player route', () {
    testWidgets('should show the track listened to before the restart', (
      tester,
    ) async {
      final store = MemoryResumeStore();
      await store.save(
        ResumePoint(
          queue: PlaybackQueue.startingAt([trackOf('one'), trackOf('two')], 1)!,
          position: const Duration(seconds: 42),
        ),
      );
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [resumeStoreProvider.overrideWithValue(store)],
      );

      await openDeepLink(tester, container, AppRoutes.home);
      await tester.pumpAndSettle();

      expect(find.text('two'), findsOneWidget);
      expect(find.byTooltip('Play'), findsOneWidget);
    });

    testWidgets('should keep the player for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.player);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open from the mini player and minimize back', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
        trackOf('two'),
      ], 0);
      await tester.pumpAndSettle();

      await tester.tap(find.text('one'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.player);
      // Le plein écran remplace le mini-lecteur : une seule fois le titre.
      expect(find.text('one').hitTestable(), findsOneWidget);

      await tester.tap(find.byTooltip('Minimize the player'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.home);
    });

    testWidgets('should unfold the queue in the full player', (tester) async {
      final container = await _playing(tester);

      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.player);
      expect(find.text('Next up').hitTestable(), findsOneWidget);
    });

    testWidgets('should keep the queue unfolded when coming back', (
      tester,
    ) async {
      final container = await _playing(tester);
      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Minimize the player'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('one'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.player);
      expect(find.text('Next up').hitTestable(), findsOneWidget);

      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();
      expect(find.text('Next up').hitTestable(), findsNothing);
    });

    testWidgets('should pause with the space bar in the full player', (
      tester,
    ) async {
      final container = await _playing(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(
        container.read(playerControllerProvider).status,
        PlaybackStatus.paused,
      );
    });

    testWidgets('should pause with the space bar on the account pages', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
      ], 0);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();

      expect(
        container.read(playerControllerProvider).status,
        PlaybackStatus.paused,
      );
    });

    testWidgets('should say that nothing plays, and close to home', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.player);
      await tester.pumpAndSettle();

      expect(find.text('Nothing is playing').hitTestable(), findsOneWidget);

      await tester.tap(find.byTooltip('Minimize the player'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.home);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      await container.read(playerControllerProvider.notifier).playAll([
        trackOf('one'),
      ], 0);
      await openDeepLink(tester, container, AppRoutes.player);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Queue'));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
