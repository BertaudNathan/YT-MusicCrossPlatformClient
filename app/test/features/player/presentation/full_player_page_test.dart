import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/full_player.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

import '../../../core/routing/router_harness.dart';
import '../../library/application/library_fakes.dart';
import '../../library/library_samples.dart';
import '../player_fakes.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

/// Téléphone en portrait : le lecteur tient sans défiler.
Future<ProviderContainer> _playing(
  WidgetTester tester, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(400, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await pumpApp(
    tester,
    Authenticated(_account),
    overrides: overrides,
  );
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

final Finder _artwork = find.descendant(
  of: find.byType(FullPlayer),
  matching: find.byType(ArtworkImage),
);

Future<void> _swipe(WidgetTester tester, Offset offset) async {
  await tester.fling(_artwork, offset, 1000);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should unfold the queue when the artwork is swiped up', (
    tester,
  ) async {
    final container = await _playing(tester);

    await _swipe(tester, const Offset(0, -200));

    expect(visiblePath(container), AppRoutes.player);
    expect(find.text('Next up').hitTestable(), findsOneWidget);
  });

  testWidgets('should fold the queue, then minimize, when swiped down', (
    tester,
  ) async {
    final container = await _playing(tester);
    await _swipe(tester, const Offset(0, -200));

    await _swipe(tester, const Offset(0, 200));

    expect(visiblePath(container), AppRoutes.player);
    expect(find.text('Next up').hitTestable(), findsNothing);

    await _swipe(tester, const Offset(0, 200));

    expect(visiblePath(container), AppRoutes.home);
  });

  testWidgets('should keep the controls while the queue is shown', (
    tester,
  ) async {
    await _playing(tester);

    await tester.tap(find.byTooltip('Queue'));
    await tester.pumpAndSettle();

    expect(find.text('Next up').hitTestable(), findsOneWidget);
    for (final tooltip in ['Previous track', 'Next track', 'Repeat: off']) {
      expect(find.byTooltip(tooltip).hitTestable(), findsOneWidget);
    }
  });

  testWidgets('should fold the queue when its list is pulled down', (
    tester,
  ) async {
    final container = await _playing(tester);
    await tester.tap(find.byTooltip('Queue'));
    await tester.pumpAndSettle();

    await tester.fling(find.text('Next up'), const Offset(0, 200), 1000);
    await tester.pumpAndSettle();

    expect(visiblePath(container), AppRoutes.player);
    expect(find.text('Next up').hitTestable(), findsNothing);
  });

  testWidgets('should play the next track when swiped to the left', (
    tester,
  ) async {
    final container = await _playing(tester);

    await _swipe(tester, const Offset(-200, 0));

    expect(container.read(playerControllerProvider).track?.title, 'two');
  });

  testWidgets('should offer to add the current track to a playlist', (
    tester,
  ) async {
    final edits = FakePlaylistEdits();
    await _playing(
      tester,
      overrides: [
        libraryRepositoryProvider.overrideWithValue(
          FakeLibraryRepository(kept: sampleLibrary),
        ),
        playlistEditsProvider.overrideWithValue(edits),
      ],
    );

    await tester.tap(find.byTooltip('Add to a playlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soirée'));
    await tester.pumpAndSettle();

    final [(playlist, track)] = edits.added;
    expect((playlist, track.title), (party.id, 'one'));
  });
}
