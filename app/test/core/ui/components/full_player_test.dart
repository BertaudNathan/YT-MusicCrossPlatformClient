import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_carousel.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/components/full_player.dart';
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

FullPlayer _player({void Function(String)? on}) => FullPlayer(
  title: 'Instant Crush',
  credits: _credits(on),
  artworks: const [null, null, null],
  queuePosition: 1,
  onJump: (position) => on?.call('jump $position'),
  playing: true,
  loading: false,
  position: const Duration(seconds: 30),
  duration: const Duration(minutes: 5, seconds: 38),
  onPrevious: () => on?.call('previous'),
  onToggle: () => on?.call('toggle'),
  onNext: () => on?.call('next'),
  onSeek: (_) => on?.call('seek'),
  onSwipeUp: () => on?.call('up'),
  onSwipeDown: () => on?.call('down'),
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
  Size size, {
  double scale = 1,
  ThemeData? theme,
  void Function(String)? on,
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return pumpComponent(
    tester,
    MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
      child: _player(on: on),
    ),
    theme: theme,
  );
}

double _artworkSide(WidgetTester tester) =>
    tester.getSize(find.byType(ArtworkImage)).width;

void main() {
  const phone = Size(360, 780);

  testWidgets('should show the track, its controls and position', (
    tester,
  ) async {
    await _pumpAt(tester, phone);

    expect(find.text('Instant Crush'), findsOneWidget);
    expect(
      find.text(
        'Daft Punk, Julian Casablancas · Random Access Memories',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('should title the page with the track', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpAt(tester, phone);
    final title = tester.getSemantics(find.text('Instant Crush'));

    expect(title.getSemanticsData().headingLevel, 1);
    handle.dispose();
  });

  testWidgets('should open the album from its name', (tester) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    await tester.tapOnText(find.textRange.ofSubstring('Random Access'));

    expect(calls, ['album']);
    expect(find.byType(PlaybackControls), findsOneWidget);
    expect(find.byType(SeekBar), findsOneWidget);
  });

  testWidgets('should give the artwork most of a phone width', (tester) async {
    await _pumpAt(tester, phone);

    expect(_artworkSide(tester), greaterThan(phone.width * 0.7));
  });

  testWidgets('should fill a landscape screen without scrolling', (
    tester,
  ) async {
    for (final size in const [
      Size(1600, 1000),
      Size(1280, 744),
      Size(780, 300),
    ]) {
      await _pumpAt(tester, size);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Repeat: off').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(
        _artworkSide(tester),
        inInclusiveRange(size.height * 0.3, 720),
        reason: '$size',
      );
      // Titre à gauche des commandes, sous la pochette.
      final title = tester.getRect(find.text('Instant Crush'));
      final play = tester.getRect(find.byTooltip('Pause'));
      expect(title.right, lessThan(play.left));
      expect(
        title.top,
        greaterThan(tester.getRect(find.byType(ArtworkImage)).bottom),
      );
    }
  });

  testWidgets('should keep every control in the half left by the queue', (
    tester,
  ) async {
    await _pumpAt(tester, const Size(360, 270));

    for (final tooltip in ['Shuffle', 'Previous track', 'Pause']) {
      expect(find.byTooltip(tooltip).hitTestable(), findsOneWidget);
    }
    expect(find.byTooltip('Next track').hitTestable(), findsOneWidget);
    expect(find.byTooltip('Repeat: off').hitTestable(), findsOneWidget);
    expect(find.byType(SeekBar).hitTestable(), findsOneWidget);
    expect(find.text('Instant Crush').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('should pass swipes from anywhere on the player', (tester) async {
    final calls = <String>[];
    await _pumpAt(tester, phone, on: calls.add);

    await tester.fling(find.text('Instant Crush'), const Offset(0, -150), 1000);
    await tester.fling(find.text('Instant Crush'), const Offset(0, 150), 1000);

    expect(calls, ['up', 'down']);
  });

  testWidgets('should frame the controls with shuffle and repeat', (
    tester,
  ) async {
    final calls = <String>[];
    await pumpComponent(tester, _player(on: calls.add));

    for (final tooltip in ['Shuffle', 'Previous track', 'Pause']) {
      await tester.tap(find.byTooltip(tooltip));
    }
    await tester.tap(find.byTooltip('Next track'));
    await tester.tap(find.byTooltip('Repeat: off'));

    expect(calls, ['shuffle', 'previous', 'toggle', 'next', 'repeat']);
  });

  testWidgets('should jump to the track whose artwork is swiped in', (
    tester,
  ) async {
    final calls = <String>[];
    await _pumpAt(tester, phone, on: calls.add);

    await tester.fling(
      find.byType(ArtworkCarousel),
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();

    expect(calls, ['jump 2']);
  });

  testWidgets('should show the next artwork during the swipe', (tester) async {
    await _pumpAt(tester, phone);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ArtworkCarousel)),
    );
    await gesture.moveBy(const Offset(-60, 0));
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();

    expect(find.byType(ArtworkImage), findsNWidgets(2));
    await gesture.up();
  });

  testWidgets('should pass swipes up and down on the artwork', (tester) async {
    final calls = <String>[];
    await _pumpAt(tester, phone, on: calls.add);

    await tester.fling(find.byType(ArtworkImage), const Offset(0, -200), 1000);
    await tester.fling(find.byType(ArtworkImage), const Offset(0, 200), 1000);

    expect(calls, ['up', 'down']);
  });

  testWidgets(
    'should scroll from outside the artwork when the player scrolls',
    (tester) async {
      final calls = <String>[];
      await _pumpAt(tester, const Size(360, 480), scale: 2, on: calls.add);

      await tester.fling(
        find.text('Instant Crush'),
        const Offset(0, -150),
        1000,
      );
      await tester.pumpAndSettle();

      expect(calls, isEmpty);
      expect(find.byTooltip('Repeat: off').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('should make the play button larger than in the mini player', (
    tester,
  ) async {
    await _pumpAt(tester, phone);

    expect(tester.getSize(find.byTooltip('Pause')).width, greaterThan(48));
  });

  testWidgets('should scroll on a phone held sideways', (tester) async {
    await _pumpAt(tester, const Size(780, 200), scale: 2);

    expect(tester.takeException(), isNull);
    // La page, pas le carrousel des pochettes.
    await tester.scrollUntilVisible(
      find.byTooltip('Repeat: off'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byTooltip('Repeat: off').hitTestable(), findsOneWidget);
  });

  testWidgets('should fit large text on a phone', (tester) async {
    await _pumpAt(tester, phone, scale: 2);

    expect(tester.takeException(), isNull);
  });

  for (final (label, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should meet accessibility guidelines ($label)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpAt(tester, phone, theme: theme);

      await expectAccessibleComponent(tester);
      handle.dispose();
    });
  }
}
