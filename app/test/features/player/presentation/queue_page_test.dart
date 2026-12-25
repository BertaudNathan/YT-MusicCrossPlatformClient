import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/queue_page.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../player_fakes.dart';
import 'player_harness.dart';

final class _Page {
  final doubles = PlayerDoubles();
  late ProviderContainer container;

  PlayerController get player =>
      container.read(playerControllerProvider.notifier);

  PlaybackQueue? get queue => container.read(playerControllerProvider).queue;

  Future<void> pump(WidgetTester tester, {ThemeData? theme}) async {
    container = ProviderContainer(overrides: doubles.overrides);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const QueuePage(),
        ),
      ),
    );
  }

  Future<void> play(WidgetTester tester, {int index = 0}) async {
    await player.playAll([
      trackOf('one'),
      trackOf('two'),
      trackOf('three'),
    ], index);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String title, String action) async {
    await tester.tap(find.byTooltip('More actions for $title'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  List<String> get titles => [for (final t in queue!.tracks) t.title];
}

void main() {
  testWidgets('should say when nothing plays', (tester) async {
    await _Page().pump(tester);

    expect(find.text('Nothing is playing'), findsOneWidget);
    expect(
      find.text('Choose a track in the search to start listening.'),
      findsOneWidget,
    );
  });

  testWidgets('should show the current track and the next ones', (
    tester,
  ) async {
    final page = _Page();
    await page.pump(tester);
    await page.play(tester);

    expect(find.text('Now playing'), findsOneWidget);
    expect(find.text('Next up'), findsOneWidget);
    expect(find.text('one'), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
    expect(find.text('three'), findsOneWidget);
  });

  testWidgets('should say when no track comes next', (tester) async {
    final page = _Page();
    await page.pump(tester);
    await page.play(tester, index: 2);

    expect(find.text('No track after this one.'), findsOneWidget);
    expect(find.text('one'), findsNothing);
  });

  testWidgets('should play a track touched in the queue', (tester) async {
    final page = _Page();
    await page.pump(tester);
    await page.play(tester);

    await tester.tap(find.text('three'));
    await tester.pumpAndSettle();

    expect(page.queue?.current.title, 'three');
  });

  testWidgets('should remove and move tracks from their menu', (tester) async {
    final page = _Page();
    await page.pump(tester);
    await page.play(tester);

    await page.choose(tester, 'two', 'Move down');
    expect(page.titles, ['one', 'three', 'two']);

    await page.choose(tester, 'three', 'Remove from queue');
    expect(page.titles, ['one', 'two']);
    expect(find.text('three'), findsNothing);
  });

  testWidgets('should not offer to remove the current track', (tester) async {
    final page = _Page();
    await page.pump(tester);
    await page.play(tester);

    await tester.tap(find.byTooltip('More actions for one'));
    await tester.pumpAndSettle();

    expect(find.text('Add to a playlist'), findsOneWidget);
    expect(find.text('Remove from queue'), findsNothing);
  });

  testWidgets('should leave shuffle and repeat to the player bar', (
    tester,
  ) async {
    final page = _Page();
    await page.pump(tester);
    await page.play(tester);

    expect(find.byTooltip('Shuffle'), findsNothing);
    expect(find.byTooltip('Repeat: off'), findsNothing);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should meet accessibility guidelines ($name)', (tester) async {
      final handle = tester.ensureSemantics();
      final page = _Page();
      await page.pump(tester, theme: theme);
      await page.play(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('should offer to add any track of the queue to a playlist', (
    tester,
  ) async {
    final page = _Page();
    await page.pump(tester);
    await page.play(tester);

    for (final title in ['one', 'two']) {
      await tester.tap(find.byTooltip('More actions for $title'));
      await tester.pumpAndSettle();
      expect(find.text('Add to a playlist'), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
    }
  });
}
