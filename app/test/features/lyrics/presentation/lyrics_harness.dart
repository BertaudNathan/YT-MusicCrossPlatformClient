import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

import '../../../core/routing/router_harness.dart';
import '../../player/player_fakes.dart';
import '../../settings/settings_fakes.dart';
import '../lyrics_fakes.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

/// Lecteur plein écran d'un téléphone, « one » en lecture avant « two ».
Future<ProviderContainer> playWithLyrics(
  WidgetTester tester,
  FakeLyricsSource source, {
  Size size = const Size(400, 860),
  FakeEngine? engine,
  FakeSettingsStore? settings,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await pumpApp(
    tester,
    Authenticated(_account),
    engine: engine,
    settings: settings,
    overrides: [lyricsSourceProvider.overrideWithValue(source)],
  );
  await openDeepLink(tester, container, AppRoutes.home);
  await container.read(playerControllerProvider.notifier).playAll([
    trackOf('one'),
    trackOf('two'),
  ], 0);
  await tester.pumpAndSettle();
  await openDeepLink(tester, container, AppRoutes.player);
  await tester.pumpAndSettle();
  return container;
}

/// Ouvre ou ferme un panneau du lecteur.
Future<void> togglePanel(WidgetTester tester, [String panel = 'Lyrics']) async {
  await tester.tap(find.byTooltip(panel));
  await tester.pumpAndSettle();
}
