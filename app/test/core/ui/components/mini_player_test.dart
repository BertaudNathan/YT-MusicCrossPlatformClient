import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/mini_player.dart';
import 'package:ytmusic_client/core/ui/components/playback_controls.dart';
import 'package:ytmusic_client/core/ui/components/seek_bar.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

import 'component_harness.dart';

MiniPlayer _player({void Function(String)? on, bool queue = true}) =>
    MiniPlayer(
      title: 'Instant Crush',
      subtitle: 'Daft Punk, Julian Casablancas',
      artwork: null,
      playing: true,
      loading: false,
      position: const Duration(seconds: 30),
      duration: const Duration(minutes: 5, seconds: 38),
      onPrevious: () => on?.call('previous'),
      onToggle: () => on?.call('toggle'),
      onNext: () => on?.call('next'),
      onSeek: (_) => on?.call('seek'),
      onOpenQueue: queue ? () => on?.call('queue') : null,
    );

void main() {
  testWidgets('should show the track and its controls', (tester) async {
    await pumpComponent(tester, _player());

    expect(find.text('Instant Crush'), findsOneWidget);
    expect(find.text('Daft Punk, Julian Casablancas'), findsOneWidget);
    expect(find.byType(PlaybackControls), findsOneWidget);
    expect(find.byType(SeekBar), findsOneWidget);
  });

  testWidgets('should pass the controls on', (tester) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    await tester.tap(find.byTooltip('Pause'));

    expect(calls, ['toggle']);
  });

  testWidgets('should open the queue', (tester) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    await tester.tap(find.byTooltip('Queue'));

    expect(calls, ['queue']);
  });

  testWidgets('should hide the queue button where it leads nowhere', (
    tester,
  ) async {
    await pumpComponent(tester, _player(queue: false));

    expect(find.byTooltip('Queue'), findsNothing);
  });

  for (final (label, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should meet accessibility guidelines ($label)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(tester, _player(), theme: theme);

      await expectAccessibleComponent(tester);
      handle.dispose();
    });
  }

  testWidgets('should fit large text on a phone', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpComponent(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _player(),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
