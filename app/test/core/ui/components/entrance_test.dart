import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/entrance.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';

Future<void> _pump(WidgetTester tester, {bool still = false}) =>
    tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: const Column(
            children: [
              Entrance(child: Text('first')),
              Entrance(order: 2, child: Text('third')),
            ],
          ),
        ),
      ),
    );

double _opacityOf(WidgetTester tester, String text) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
    )
    .opacity;

void main() {
  group('Entrance', () {
    testWidgets('should bring its child in, each in turn', (tester) async {
      await _pump(tester);
      expect(_opacityOf(tester, 'first'), 0);

      await tester.pump(AppDurations.stagger * 2);
      expect(_opacityOf(tester, 'first'), greaterThan(0));
      expect(_opacityOf(tester, 'third'), 0);

      await tester.pumpAndSettle();
      expect(_opacityOf(tester, 'first'), 1);
      expect(_opacityOf(tester, 'third'), 1);
    });

    testWidgets('should be there at once without animations', (tester) async {
      await _pump(tester, still: true);

      expect(_opacityOf(tester, 'third'), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
