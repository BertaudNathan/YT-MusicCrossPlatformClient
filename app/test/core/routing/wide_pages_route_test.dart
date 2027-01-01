import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/duration_text.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../features/library/application/library_fakes.dart';
import '../../features/library/library_samples.dart';
import '../ui/components/component_harness.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

Future<ProviderContainer> _open(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  String path = AppRoutes.home,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await pumpApp(
    tester,
    Authenticated(_account),
    overrides: [
      libraryRepositoryProvider.overrideWithValue(
        FakeLibraryRepository(kept: sampleLibrary),
      ),
      playlistRepositoryProvider.overrideWithValue(
        FakePlaylistRepository(kept: [samplePlaylist]),
      ),
    ],
  );
  await openDeepLink(tester, container, path);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  for (final (width, scale) in [(1280.0, 1.0), (1280.0, 2.0), (1024.0, 1.0)]) {
    testWidgets('should put a playlist beside its tracks ($width, x$scale)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final handle = tester.ensureSemantics();

      await _open(
        tester,
        size: Size(width, 768),
        path: AppRoutes.playlistOf(running.id.value),
      );

      final play = tester.getRect(find.byIcon(Icons.play_arrow).first);
      final track = tester.getRect(find.text('Get Lucky').last);
      expect(track.left, greaterThan(play.right));
      expect(track.top, lessThan(play.top));
      expect(tester.takeException(), isNull);
      await expectAccessibleComponent(tester);
      handle.dispose();
    });
  }

  testWidgets('should align the durations at the end of the rows', (
    tester,
  ) async {
    await _open(tester, path: AppRoutes.playlistOf(running.id.value));

    final duration = durationText(
      luckyInPlaylist.duration!,
      lookupAppLocalizations(const Locale('en')),
    );
    expect(find.text(duration), findsOneWidget);
    expect(
      tester.getRect(find.text(duration)).left,
      greaterThan(tester.getRect(find.text('Get Lucky').last).right),
    );
  });

  for (final path in [AppRoutes.liked, AppRoutes.library]) {
    testWidgets('should fill a wide screen at $path', (tester) async {
      final handle = tester.ensureSemantics();

      await _open(tester, path: path);

      expect(tester.takeException(), isNull);
      await expectAccessibleComponent(tester);
      handle.dispose();
    });
  }

  testWidgets('should keep the edited tracks when the window narrows', (
    tester,
  ) async {
    await _open(tester, path: AppRoutes.playlistOf(running.id.value));
    await tester.tap(find.byTooltip('Edit tracks'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 '), findsWidgets);

    tester.view.physicalSize = const Size(700, 900);
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
  });
}
