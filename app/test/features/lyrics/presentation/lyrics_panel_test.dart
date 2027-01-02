import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

import '../../../core/ui/components/component_harness.dart';
import '../lyrics_fakes.dart';
import 'lyrics_harness.dart';

final Finder _firstLine = find.text('A made-up line');

void main() {
  testWidgets('should show the lyrics and their source', (tester) async {
    final source = FakeLyricsSource();
    await playWithLyrics(tester, source);
    expect(source.asked, isEmpty);

    await togglePanel(tester);

    expect(source.asked, [('one________', 'en')]);
    expect(_firstLine.hitTestable(), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Source: Example'),
      100,
      scrollable: find
          .ancestor(of: _firstLine, matching: find.byType(Scrollable))
          .first,
    );
    expect(find.text('Source: Example').hitTestable(), findsOneWidget);
    expect(find.byTooltip('Next track').hitTestable(), findsOneWidget);
  });

  testWidgets('should close without asking for the next track', (tester) async {
    final source = FakeLyricsSource();
    final container = await playWithLyrics(tester, source);
    await togglePanel(tester);

    await togglePanel(tester);
    await container.read(playerControllerProvider.notifier).next();
    await tester.pumpAndSettle();

    expect(_firstLine.hitTestable(), findsNothing);
    expect(source.asked, hasLength(1));

    await togglePanel(tester);

    expect(source.asked.last, ('two________', 'en'));
  });

  testWidgets('should not ask twice for the same track', (tester) async {
    final source = FakeLyricsSource();
    await playWithLyrics(tester, source);

    await togglePanel(tester);
    await togglePanel(tester);
    await togglePanel(tester);

    expect(_firstLine.hitTestable(), findsOneWidget);
    expect(source.asked, hasLength(1));
  });

  testWidgets('should replace the queue and be replaced by it', (tester) async {
    await playWithLyrics(tester, FakeLyricsSource());

    await togglePanel(tester, 'Queue');
    await togglePanel(tester);

    expect(find.text('Next up').hitTestable(), findsNothing);
    expect(_firstLine.hitTestable(), findsOneWidget);

    await togglePanel(tester, 'Queue');

    expect(find.text('Next up').hitTestable(), findsOneWidget);
    expect(_firstLine.hitTestable(), findsNothing);
  });

  testWidgets('should follow the track, without the lyrics of the last', (
    tester,
  ) async {
    final source = FakeLyricsSource();
    final container = await playWithLyrics(tester, source);
    await togglePanel(tester);
    final hold = source.hold = Completer<void>();
    source.outcome = Success(Lyrics(lines: plainLines(['Next lyrics'])));

    await container.read(playerControllerProvider.notifier).next();
    await tester.pump();
    await tester.pump();

    expect(_firstLine, findsNothing);
    expect(find.bySemanticsLabel('Loading the lyrics'), findsOneWidget);

    hold.complete();
    await tester.pumpAndSettle();

    expect(find.text('Next lyrics').hitTestable(), findsOneWidget);
  });

  testWidgets('should let a screen reader read line by line', (tester) async {
    await playWithLyrics(tester, FakeLyricsSource());

    await togglePanel(tester);

    expect(find.bySemanticsLabel('A made-up line'), findsOneWidget);
    expect(find.bySemanticsLabel('Another one'), findsOneWidget);
  });

  testWidgets('should say that a track has no lyrics', (tester) async {
    final source = FakeLyricsSource()..outcome = const Err(LyricsFailure.none);
    await playWithLyrics(tester, source);

    await togglePanel(tester);

    expect(find.text('No lyrics for this track.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('should say why it failed and try again', (tester) async {
    final source = FakeLyricsSource()
      ..outcome = const Err(LyricsFailure.offline);
    await playWithLyrics(tester, source);
    await togglePanel(tester);
    expect(find.textContaining('You are offline'), findsOneWidget);

    source.outcome = Success(sampleLyrics);
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(_firstLine.hitTestable(), findsOneWidget);
  });

  testWidgets('should be accessible on a phone and a computer', (tester) async {
    for (final size in [const Size(400, 860), const Size(1400, 900)]) {
      await playWithLyrics(tester, FakeLyricsSource(), size: size);
      await togglePanel(tester);

      await expectAccessibleComponent(tester);

      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('should scroll with the keyboard', (tester) async {
    final source = FakeLyricsSource()
      ..outcome = Success(
        Lyrics(lines: plainLines([for (var i = 0; i < 90; i++) 'L$i'])),
      );
    await playWithLyrics(tester, source, size: const Size(1400, 900));
    await togglePanel(tester);
    final node = Focus.of(tester.element(find.text('L0')))..requestFocus();
    await tester.pumpAndSettle();
    expect(node.skipTraversal, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();

    expect(find.text('L0').hitTestable(), findsNothing);
  }, variant: TargetPlatformVariant.desktop());
}
