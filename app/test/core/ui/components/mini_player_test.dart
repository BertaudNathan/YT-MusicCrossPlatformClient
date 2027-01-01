import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/components/mini_player.dart';
import 'package:ytmusic_client/core/ui/components/playback_controls.dart';
import 'package:ytmusic_client/core/ui/components/seek_bar.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

import 'component_harness.dart';

/// Artistes et album, l'album et le premier artiste avec leur page.
List<List<CreditLink>> _credits(void Function(String)? on) => [
  [
    CreditLink(
      'Daft Punk',
      onOpen: () => on?.call('artist'),
      openLabel: 'Go to artist Daft Punk',
    ),
    const CreditLink('Julian Casablancas'),
  ],
  [
    CreditLink(
      'Random Access Memories',
      onOpen: () => on?.call('album'),
      openLabel: 'Go to album',
    ),
  ],
];

MiniPlayer _player({void Function(String)? on, bool queue = true}) =>
    MiniPlayer(
      title: 'Instant Crush',
      credits: _credits(on),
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
      onOpenPlayer: () => on?.call('player'),
      shuffleControl: AppIconButton(
        icon: Icons.shuffle,
        label: 'Shuffle',
        onPressed: () => on?.call('shuffle'),
      ),
      repeatControl: AppIconButton(
        icon: Icons.repeat,
        label: 'Repeat: off',
        onPressed: () => on?.call('repeat'),
      ),
    );

Future<void> _pumpAt(
  WidgetTester tester,
  double width, {
  double scale = 1,
  void Function(String)? on,
}) {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return pumpComponent(
    tester,
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 800),
        textScaler: TextScaler.linear(scale),
      ),
      child: _player(on: on),
    ),
  );
}

double _top(WidgetTester tester, String tooltip) =>
    tester.getCenter(find.byTooltip(tooltip)).dy;

void main() {
  testWidgets('should show the track and its controls', (tester) async {
    await pumpComponent(tester, _player());

    expect(find.text('Instant Crush'), findsOneWidget);
    expect(
      find.text(
        'Daft Punk, Julian Casablancas · Random Access Memories',
        findRichText: true,
      ),
      findsOneWidget,
    );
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

  testWidgets('should change track when the track is swiped sideways', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    await tester.fling(find.text('Instant Crush'), const Offset(-150, 0), 1000);
    await tester.pump();
    await tester.fling(find.text('Instant Crush'), const Offset(150, 0), 1000);

    expect(calls, ['next', 'previous']);
  });

  testWidgets('should open the full player when the track is swiped up', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    await tester.fling(find.text('Instant Crush'), const Offset(0, -150), 1000);

    expect(calls, ['player']);
  });

  testWidgets('should open the full player from the track', (tester) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    await tester.tap(find.text('Instant Crush'));
    await tester.tap(find.bySemanticsLabel(RegExp('Open the player')));

    expect(calls, ['player', 'player']);
  });

  testWidgets('should expose the track area as a single button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, _player());

    // Un seul nœud, sans enfants fusionnés : le pont d'accessibilité de
    // Windows perd sinon le fil de l'arbre à chaque mise à jour de position.
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Open the player')),
    );
    expect(
      node,
      isSemantics(
        label:
            'Open the player, Instant Crush, '
            'Daft Punk, Julian Casablancas · Random Access Memories',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      node,
      isSemantics(
        customActions: const [
          CustomSemanticsAction(label: 'Go to artist Daft Punk'),
          CustomSemanticsAction(label: 'Go to album'),
        ],
      ),
    );
    expect(node.mergeAllDescendantsIntoThisNode, isFalse);
    expect(node.childrenCount, 0);
    handle.dispose();
  });

  testWidgets('should frame the controls with shuffle and repeat', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    await tester.tap(find.byTooltip('Shuffle'));
    await tester.tap(find.byTooltip('Repeat: off'));

    expect(calls, ['shuffle', 'repeat']);
    final shuffle = tester.getCenter(find.byTooltip('Shuffle')).dx;
    final previous = tester.getCenter(find.byTooltip('Previous track')).dx;
    final next = tester.getCenter(find.byTooltip('Next track')).dx;
    final repeat = tester.getCenter(find.byTooltip('Repeat: off')).dx;
    expect(shuffle < previous && next < repeat, isTrue);
  });

  testWidgets('should keep one row on a wide screen', (tester) async {
    await _pumpAt(tester, 1200);

    expect(_top(tester, 'Shuffle'), _top(tester, 'Queue'));
  });

  testWidgets('should put the controls on their own row on a phone', (
    tester,
  ) async {
    await _pumpAt(tester, 360);

    expect(_top(tester, 'Shuffle'), greaterThan(_top(tester, 'Queue')));
    expect(_top(tester, 'Shuffle'), _top(tester, 'Repeat: off'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('should open the player, not a page, from a name on a phone', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final calls = <String>[];
    await _pumpAt(tester, 360, on: calls.add);

    await tester.tapOnText(find.textRange.ofSubstring('Daft Punk'));

    expect(calls, ['player']);
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('^Open the player')),
    );
    expect(node.getSemanticsData().customSemanticsActionIds ?? [], isEmpty);
    handle.dispose();
  });

  testWidgets('should open the artist from the name on a wide screen', (
    tester,
  ) async {
    final calls = <String>[];
    await _pumpAt(tester, 1200, on: calls.add);

    await tester.tapOnText(find.textRange.ofSubstring('Daft Punk'));

    expect(calls, ['artist']);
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
    await _pumpAt(tester, 360, scale: 2);

    expect(tester.takeException(), isNull);
  });
}
