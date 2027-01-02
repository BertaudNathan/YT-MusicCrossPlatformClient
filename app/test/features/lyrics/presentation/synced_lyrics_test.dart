import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';

import '../../../core/ui/components/component_harness.dart';
import '../../player/player_fakes.dart';
import '../../settings/settings_fakes.dart';
import '../lyrics_fakes.dart';
import 'lyrics_harness.dart';

/// Panneau des paroles ouvert sur 40 lignes minutées.
final class _Synced {
  final engine = FakeEngine();
  final settings = FakeSettingsStore();
  late final ProviderContainer container;

  Future<void> open(WidgetTester tester, {Size? size}) async {
    final source = FakeLyricsSource()..outcome = Success(timedLyrics(40));
    container = await playWithLyrics(
      tester,
      source,
      size: size ?? const Size(400, 860),
      engine: engine,
      settings: settings,
    );
    await togglePanel(tester);
  }

  /// La musique arrive à la ligne [line].
  Future<void> reach(WidgetTester tester, int line) async {
    engine.positionChanges.add(Duration(seconds: 10 * (line + 1)));
    await tester.pumpAndSettle();
  }
}

bool _shown(String line) => find.text(line).hitTestable().evaluate().isNotEmpty;

bool _bold(WidgetTester tester, String line) =>
    tester.widget<Text>(find.text(line)).style?.fontWeight == FontWeight.bold;

Future<void> _dragLyrics(WidgetTester tester) async {
  await tester.drag(find.text('L1'), const Offset(0, -120));
  await tester.pumpAndSettle();
}

const _follow = 'Follow the music';

void main() {
  testWidgets('should follow the music, line after line', (tester) async {
    final synced = _Synced();
    await synced.open(tester);
    expect(_bold(tester, 'L0'), isFalse);

    await synced.reach(tester, 0);
    expect(_bold(tester, 'L0'), isTrue);

    await synced.reach(tester, 30);

    expect(_shown('L30'), isTrue);
    expect(_bold(tester, 'L30'), isTrue);
    expect(_bold(tester, 'L0'), isFalse);
  });

  testWidgets('should show the current line when it opens', (tester) async {
    final synced = _Synced();
    await synced.open(tester);
    await togglePanel(tester);
    await synced.reach(tester, 30);

    await togglePanel(tester);

    expect(_shown('L30'), isTrue);
  });

  testWidgets('should move the music to the line tapped', (tester) async {
    final synced = _Synced();
    await synced.open(tester);

    await tester.tap(find.text('L2'));
    await tester.pumpAndSettle();

    expect(synced.engine.calls, contains('seek 30'));
  });

  testWidgets('should leave the hand that scrolls alone for a while', (
    tester,
  ) async {
    final synced = _Synced();
    await synced.open(tester);
    await synced.reach(tester, 0);

    await _dragLyrics(tester);
    await synced.reach(tester, 30);
    expect(_shown('L30'), isFalse);

    await tester.pump(AppDurations.handsOff);
    await tester.pumpAndSettle();
    expect(_shown('L30'), isTrue);
  });

  testWidgets('should stop following, and remember it', (tester) async {
    final synced = _Synced();
    await synced.open(tester);

    await tester.tap(find.byTooltip(_follow));
    await synced.reach(tester, 30);

    expect(_shown('L30'), isFalse);
    expect(_bold(tester, 'L30'), isTrue);
    expect(synced.settings.savedLyricsFollow, isFalse);

    await tester.tap(find.byTooltip(_follow));
    await tester.pumpAndSettle();

    expect(_shown('L30'), isTrue);
  });

  testWidgets('should jump without animation when motion is reduced', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final synced = _Synced();
    await synced.open(tester);

    synced.engine.positionChanges.add(const Duration(seconds: 310));
    await tester.pump();
    await tester.pump();

    expect(_shown('L30'), isTrue);
  });

  testWidgets('should not move what a screen reader is reading', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final synced = _Synced();
    await synced.open(tester);

    await synced.reach(tester, 30);

    expect(_shown('L30'), isFalse);
  });

  testWidgets('should tell each line as a button, never on its own', (
    tester,
  ) async {
    final synced = _Synced();
    await synced.open(tester);

    await synced.reach(tester, 1);

    SemanticsData read(String line) =>
        tester.getSemantics(find.text(line)).getSemanticsData();
    expect(read('L1').label, 'L1');
    expect(read('L1').flagsCollection.isButton, isTrue);
    expect(read('L1').flagsCollection.isLiveRegion, isFalse);
    expect(read('L1').flagsCollection.isSelected, Tristate.isTrue);
    expect(read('L2').flagsCollection.isSelected, Tristate.isFalse);
  });

  testWidgets('should press a line with the keyboard', (tester) async {
    final synced = _Synced();
    await synced.open(tester, size: const Size(1400, 900));
    Focus.of(tester.element(find.text('L3'))).requestFocus();
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(synced.engine.calls, contains('seek 40'));
  });

  testWidgets('should have no switch for lyrics without times', (tester) async {
    await playWithLyrics(tester, FakeLyricsSource());

    await togglePanel(tester);

    expect(find.byTooltip(_follow), findsNothing);
  });

  testWidgets('should be accessible', (tester) async {
    for (final size in [const Size(400, 860), const Size(1400, 900)]) {
      final synced = _Synced();
      await synced.open(tester, size: size);
      await synced.reach(tester, 2);

      await expectAccessibleComponent(tester);

      await tester.pumpWidget(const SizedBox());
    }
  });
}
