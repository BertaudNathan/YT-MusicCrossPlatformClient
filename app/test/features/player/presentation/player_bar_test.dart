import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/mini_player.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_shell.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../player_fakes.dart';
import 'player_harness.dart';

final class _Bar {
  final doubles = PlayerDoubles();
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) async {
    container = ProviderContainer(overrides: doubles.overrides);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // La coquille des pages du compte : la barre et les contrôles du
          // système.
          home: const Scaffold(body: PlayerShell(child: SizedBox.expand())),
        ),
      ),
    );
  }

  Future<void> play(WidgetTester tester, {int index = 0}) async {
    await container.read(playerControllerProvider.notifier).playAll([
      trackOf('one'),
      trackOf('two'),
    ], index);
    await tester.pumpAndSettle();
  }

  PlaybackQueue? get queue => container.read(playerControllerProvider).queue;
}

void main() {
  testWidgets('should stay hidden before anything plays', (tester) async {
    await _Bar().pump(tester);

    expect(find.byType(MiniPlayer), findsNothing);
  });

  testWidgets('should show and announce the track that starts', (tester) async {
    final bar = _Bar();
    await bar.pump(tester);

    await bar.play(tester);

    expect(find.text('one'), findsOneWidget);
    expect(find.text('Daft Punk'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Now playing one'),
    );
  });

  testWidgets('should show the track in the system controls', (tester) async {
    final bar = _Bar();
    await bar.pump(tester);

    await bar.play(tester);

    expect(bar.doubles.controls.last.track.title, 'one');
    expect(bar.doubles.controls.last.playing, isTrue);
  });

  testWidgets('should obey the system controls', (tester) async {
    final bar = _Bar();
    await bar.pump(tester);
    await bar.play(tester);

    bar.doubles.controls.press(const NextCommand());
    await tester.pumpAndSettle();

    expect(find.text('two'), findsOneWidget);
  });

  testWidgets('should pause, skip and seek', (tester) async {
    final bar = _Bar();
    await bar.pump(tester);
    await bar.play(tester);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Play'), findsOneWidget);
    await tester.tap(find.byTooltip('Next track'));
    await tester.pumpAndSettle();

    expect(find.text('two'), findsOneWidget);
    expect(bar.doubles.engine.calls, contains('pause'));
  });

  testWidgets('should switch shuffle on and off', (tester) async {
    final handle = tester.ensureSemantics();
    final bar = _Bar();
    await bar.pump(tester);
    await bar.play(tester);

    await tester.tap(find.byTooltip('Shuffle'));
    await tester.pumpAndSettle();

    expect(bar.queue?.shuffled, isTrue);
    expect(
      tester.getSemantics(find.byTooltip('Shuffle')),
      matchesSemantics(
        tooltip: 'Shuffle',
        isButton: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
        hasSelectedState: true,
        isSelected: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('should cycle the repeat modes', (tester) async {
    final bar = _Bar();
    await bar.pump(tester);
    await bar.play(tester);

    await tester.tap(find.byTooltip('Repeat: off'));
    await tester.pumpAndSettle();
    expect(bar.queue?.repeat, PlaybackRepeat.all);

    await tester.tap(find.byTooltip('Repeat: queue'));
    await tester.pumpAndSettle();
    expect(bar.queue?.repeat, PlaybackRepeat.one);
    expect(find.byTooltip('Repeat: track'), findsOneWidget);
  });

  testWidgets('should explain a track that cannot be played', (tester) async {
    final bar = _Bar();
    bar.doubles.resolver.failing['one________'] = PlaybackFailure.unavailable;
    await bar.pump(tester);

    await bar.play(tester);

    expect(find.text("This track can't be played."), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
  });

  for (final (failure, message) in [
    (PlaybackFailure.offline, "You're offline. This track needs a connection."),
    (
      PlaybackFailure.unsupported,
      'Playback is available in the installed app.',
    ),
    (
      PlaybackFailure.blocked,
      'YouTube is limiting requests for now. Try again later.',
    ),
    (PlaybackFailure.unexpected, "This track couldn't be played."),
  ]) {
    testWidgets('should explain ${failure.code}', (tester) async {
      final bar = _Bar();
      bar.doubles.resolver.failing['two________'] = failure;
      await bar.pump(tester);

      await bar.play(tester, index: 1);

      expect(find.text(message), findsOneWidget);
    });
  }

  testWidgets('should speak French to a French reader', (tester) async {
    final bar = _Bar();
    await bar.pump(tester, locale: const Locale('fr'));

    await bar.play(tester);

    expect(find.byTooltip('Mettre en pause'), findsOneWidget);
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Lecture de one'),
    );
  });

  for (final (label, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should meet accessibility guidelines ($label)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final bar = _Bar();
      await bar.pump(tester, theme: theme);
      await bar.play(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('should stop playing when the account changes', (tester) async {
    final bar = _Bar();
    await bar.pump(tester);
    await bar.play(tester);

    bar.container.read(authStateProvider.notifier).signedIn(otherAccount);
    await tester.pumpAndSettle();

    expect(bar.doubles.engine.calls, contains('dispose'));
    expect(find.byType(MiniPlayer), findsNothing);
  });
}
