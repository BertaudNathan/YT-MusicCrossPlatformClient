import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_carousel.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';

import 'component_harness.dart';

final List<Uri> _artworks = [
  for (final name in ['a', 'b', 'c'])
    Uri.parse('https://i.ytimg.com/$name.jpg'),
];

ArtworkCarousel _carousel(int current, List<int> settled) => ArtworkCarousel(
  artworks: _artworks,
  current: current,
  side: 200,
  placeholder: Icons.music_note,
  onSettled: settled.add,
);

Future<void> _pump(WidgetTester tester, Widget carousel) =>
    pumpComponent(tester, SizedBox(width: 300, child: carousel));

void main() {
  final carousel = find.byType(ArtworkCarousel);

  testWidgets('should show the current artwork only', (tester) async {
    await _pump(tester, _carousel(1, []));

    expect(find.byType(ArtworkImage), findsOneWidget);
  });

  testWidgets('should show the next artwork while it is dragged', (
    tester,
  ) async {
    await _pump(tester, _carousel(1, []));

    final gesture = await tester.startGesture(tester.getCenter(carousel));
    await gesture.moveBy(const Offset(-60, 0));
    await gesture.moveBy(const Offset(-60, 0));
    await tester.pump();

    expect(find.byType(ArtworkImage), findsNWidgets(2));
    await gesture.up();
  });

  testWidgets('should settle on the next track when flung to the left', (
    tester,
  ) async {
    final settled = <int>[];
    await _pump(tester, _carousel(1, settled));

    await tester.fling(carousel, const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();

    expect(settled, [2]);
  });

  testWidgets('should settle on the previous track when flung to the right', (
    tester,
  ) async {
    final settled = <int>[];
    await _pump(tester, _carousel(1, settled));

    await tester.fling(carousel, const Offset(200, 0), 1000);
    await tester.pumpAndSettle();

    expect(settled, [0]);
  });

  testWidgets('should come back when dragged a little', (tester) async {
    final settled = <int>[];
    await _pump(tester, _carousel(1, settled));

    await tester.timedDrag(
      carousel,
      const Offset(-40, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();

    expect(settled, isEmpty);
    expect(find.byType(ArtworkImage), findsOneWidget);
  });

  testWidgets('should go nowhere past the last track', (tester) async {
    final settled = <int>[];
    await _pump(tester, _carousel(2, settled));

    await tester.fling(carousel, const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();

    expect(settled, isEmpty);
  });

  testWidgets('should follow a track changed elsewhere, silently', (
    tester,
  ) async {
    final settled = <int>[];
    await _pump(tester, _carousel(0, settled));

    await _pump(tester, _carousel(1, settled));
    await tester.pumpAndSettle();
    await tester.fling(carousel, const Offset(-200, 0), 1000);
    await tester.pumpAndSettle();

    // Le titre 1 venu d'un bouton n'est pas renvoyé ; le geste part de lui.
    expect(settled, [2]);
  });

  testWidgets('should ignore the mouse', (tester) async {
    final settled = <int>[];
    await _pump(tester, _carousel(1, settled));

    await tester.drag(
      carousel,
      const Offset(-200, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(settled, isEmpty);
  });

  testWidgets('should not offer the gesture to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _carousel(1, []));

    final data = tester.getSemantics(carousel).getSemanticsData();

    expect(data.hasAction(SemanticsAction.scrollLeft), isFalse);
    expect(data.hasAction(SemanticsAction.scrollRight), isFalse);
    handle.dispose();
  });
}
