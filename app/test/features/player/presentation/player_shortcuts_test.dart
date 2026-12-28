import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_shortcuts.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../player_fakes.dart';
import 'player_harness.dart';

final class _Keys {
  final doubles = PlayerDoubles();
  late ProviderContainer container;
  int buttonPresses = 0;

  Future<void> pump(WidgetTester tester) async {
    container = ProviderContainer(overrides: doubles.overrides);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PlayerShortcuts(
              child: Column(
                children: [
                  const TextField(),
                  TextButton(
                    onPressed: () => buttonPresses++,
                    child: const Text('button'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> play(WidgetTester tester, {int index = 0}) async {
    await container.read(playerControllerProvider.notifier).playAll([
      trackOf('one'),
      trackOf('two'),
      trackOf('three'),
    ], index);
    await tester.pumpAndSettle();
  }

  PlaybackState get state => container.read(playerControllerProvider);

  List<String> get calls => doubles.engine.calls;
}

Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  bool control = false,
}) async {
  if (control) await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(key);
  if (control) await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should pause and resume with the space bar', (tester) async {
    final keys = _Keys();
    await keys.pump(tester);
    await keys.play(tester);

    await _press(tester, LogicalKeyboardKey.space);
    expect(keys.state.status, PlaybackStatus.paused);

    await _press(tester, LogicalKeyboardKey.space);
    expect(keys.state.status, PlaybackStatus.playing);
  });

  testWidgets('should skip five seconds with the arrows', (tester) async {
    final keys = _Keys();
    await keys.pump(tester);
    await keys.play(tester);
    await keys.container
        .read(playerControllerProvider.notifier)
        .seek(const Duration(seconds: 30));

    await _press(tester, LogicalKeyboardKey.arrowRight);
    expect(keys.calls.last, 'seek 35');

    await _press(tester, LogicalKeyboardKey.arrowLeft);
    expect(keys.calls.last, 'seek 30');
  });

  testWidgets('should change track with control and the arrows', (
    tester,
  ) async {
    final keys = _Keys();
    await keys.pump(tester);
    await keys.play(tester);

    await _press(tester, LogicalKeyboardKey.arrowRight, control: true);
    expect(keys.state.track?.title, 'two');

    await _press(tester, LogicalKeyboardKey.arrowLeft, control: true);
    expect(keys.state.track?.title, 'one');
  });

  testWidgets('should type a space in a text field', (tester) async {
    final keys = _Keys();
    await keys.pump(tester);
    await keys.play(tester);
    await tester.tap(find.byType(TextField));

    await _press(tester, LogicalKeyboardKey.space);

    expect(keys.state.status, PlaybackStatus.playing);
  });

  testWidgets('should move the caret with the arrows in a text field', (
    tester,
  ) async {
    final keys = _Keys();
    await keys.pump(tester);
    await keys.play(tester);
    await tester.tap(find.byType(TextField));

    await _press(tester, LogicalKeyboardKey.arrowRight);

    expect(keys.calls, isNot(contains('seek 5')));
  });

  testWidgets('should press the focused button with the space bar', (
    tester,
  ) async {
    final keys = _Keys();
    await keys.pump(tester);
    await keys.play(tester);
    Focus.of(tester.element(find.text('button'))).requestFocus();
    await tester.pump();

    await _press(tester, LogicalKeyboardKey.space);

    expect(keys.buttonPresses, 1);
    expect(keys.state.status, PlaybackStatus.playing);
  });

  testWidgets('should leave the keys alone when nothing plays', (tester) async {
    final keys = _Keys();
    await keys.pump(tester);

    await _press(tester, LogicalKeyboardKey.space);
    await _press(tester, LogicalKeyboardKey.arrowRight);

    expect(keys.calls, isEmpty);
  });
}
