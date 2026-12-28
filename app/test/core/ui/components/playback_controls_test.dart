import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/playback_controls.dart';

import 'component_harness.dart';

void main() {
  testWidgets('should offer pause while playing', (tester) async {
    final calls = <String>[];
    await pumpComponent(
      tester,
      PlaybackControls(
        playing: true,
        loading: false,
        onPrevious: () => calls.add('previous'),
        onToggle: () => calls.add('toggle'),
        onNext: () => calls.add('next'),
      ),
    );

    await tester.tap(find.byTooltip('Previous track'));
    await tester.tap(find.byTooltip('Pause'));
    await tester.tap(find.byTooltip('Next track'));

    expect(calls, ['previous', 'toggle', 'next']);
  });

  testWidgets('should offer play while paused', (tester) async {
    await pumpComponent(
      tester,
      PlaybackControls(
        playing: false,
        loading: false,
        onPrevious: () {},
        onToggle: () {},
        onNext: () {},
      ),
    );

    expect(find.byTooltip('Play'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsNothing);
  });

  testWidgets('should show the loading track', (tester) async {
    await pumpComponent(
      tester,
      PlaybackControls(
        playing: false,
        loading: true,
        onPrevious: () {},
        onToggle: () {},
        onNext: () {},
      ),
    );

    expect(find.bySemanticsLabel('Loading the track'), findsOneWidget);
    expect(find.byTooltip('Play'), findsNothing);
  });

  testWidgets('should disable next on the last track', (tester) async {
    await pumpComponent(
      tester,
      PlaybackControls(
        playing: true,
        loading: false,
        onPrevious: () {},
        onToggle: () {},
        onNext: null,
      ),
    );

    final next = find.ancestor(
      of: find.byIcon(Icons.skip_next),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(next).onPressed, isNull);
  });

  testWidgets('should speak French to a French reader', (tester) async {
    await pumpComponent(
      tester,
      PlaybackControls(
        playing: true,
        loading: false,
        onPrevious: () {},
        onToggle: () {},
        onNext: () {},
      ),
      locale: const Locale('fr'),
    );

    expect(find.byTooltip('Mettre en pause'), findsOneWidget);
    expect(find.byTooltip('Titre suivant'), findsOneWidget);
  });

  testWidgets('should meet accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      PlaybackControls(
        playing: true,
        loading: false,
        onPrevious: () {},
        onToggle: () {},
        onNext: () {},
      ),
    );

    await expectAccessibleComponent(tester);
    handle.dispose();
  });
}
