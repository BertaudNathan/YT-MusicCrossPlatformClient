import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/seek_bar.dart';

import 'component_harness.dart';

void main() {
  testWidgets('should show the position and the duration', (tester) async {
    await pumpComponent(
      tester,
      SeekBar(
        position: const Duration(minutes: 1, seconds: 5),
        duration: const Duration(minutes: 5, seconds: 38),
        onSeek: (_) {},
      ),
    );

    expect(find.text('1:05'), findsOneWidget);
    expect(find.text('5:38'), findsOneWidget);
  });

  testWidgets('should read the position aloud', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      SeekBar(
        position: const Duration(minutes: 1, seconds: 5),
        duration: const Duration(minutes: 5, seconds: 38),
        onSeek: (_) {},
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Position in the track')),
      isSemantics(
        label: 'Position in the track',
        value: '1:05 of 5:38',
        isSlider: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('should expose the slider as a single node', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      SeekBar(
        position: const Duration(minutes: 1, seconds: 5),
        duration: const Duration(minutes: 5, seconds: 38),
        onSeek: (_) {},
      ),
    );

    // Sans enfants fusionnés : le pont d'accessibilité de Windows perd sinon
    // le fil de l'arbre à chaque mise à jour de la position.
    final node = tester.getSemantics(
      find.bySemanticsLabel('Position in the track'),
    );
    expect(node.mergeAllDescendantsIntoThisNode, isFalse);
    expect(node.childrenCount, 0);
    handle.dispose();
  });

  testWidgets('should step ten seconds from the screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    final seeks = <Duration>[];
    await pumpComponent(
      tester,
      SeekBar(
        position: const Duration(minutes: 1, seconds: 5),
        duration: const Duration(minutes: 5, seconds: 38),
        onSeek: seeks.add,
      ),
    );
    final node = tester.getSemantics(
      find.bySemanticsLabel('Position in the track'),
    );

    expect(
      node,
      isSemantics(
        increasedValue: '1:15 of 5:38',
        decreasedValue: '0:55 of 5:38',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    tester.semantics.increase(find.semantics.byLabel('Position in the track'));
    tester.semantics.decrease(find.semantics.byLabel('Position in the track'));
    expect(seeks, const [
      Duration(minutes: 1, seconds: 15),
      Duration(seconds: 55),
    ]);
    handle.dispose();
  });

  testWidgets('should seek once the thumb is released', (tester) async {
    final seeks = <Duration>[];
    await pumpComponent(
      tester,
      SizedBox(
        width: 400,
        child: SeekBar(
          position: Duration.zero,
          duration: const Duration(minutes: 4),
          onSeek: seeks.add,
        ),
      ),
    );

    await tester.tap(find.byType(Slider));
    await tester.pump();

    expect(seeks, hasLength(1));
    expect(seeks.single.inSeconds, closeTo(120, 15));
  });

  testWidgets('should not seek without a known duration', (tester) async {
    await pumpComponent(
      tester,
      SeekBar(position: Duration.zero, duration: null, onSeek: (_) {}),
    );

    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    expect(find.text('0:00'), findsNWidgets(2));
  });

  testWidgets('should keep a position past the end on the bar', (tester) async {
    await pumpComponent(
      tester,
      SeekBar(
        position: const Duration(minutes: 6),
        duration: const Duration(minutes: 5),
        onSeek: (_) {},
      ),
    );

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.value, slider.max);
  });

  testWidgets('should meet accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      SeekBar(
        position: Duration.zero,
        duration: const Duration(minutes: 4),
        onSeek: (_) {},
      ),
    );

    await expectAccessibleComponent(tester);
    handle.dispose();
  });
}
