import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/settings/presentation/reduced_motion.dart';

Future<BuildContext> _pump(
  WidgetTester tester, {
  required bool chosen,
  bool system = false,
}) async {
  late BuildContext inside;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: system),
      child: ReducedMotion(
        chosen: chosen,
        child: Builder(
          builder: (context) {
            inside = context;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return inside;
}

PageTransitionsBuilder? _androidTransition(BuildContext context) =>
    Theme.of(context).pageTransitionsTheme.builders[TargetPlatform.android];

void main() {
  testWidgets('should keep animations when nobody asks', (tester) async {
    final context = await _pump(tester, chosen: false);

    expect(MediaQuery.disableAnimationsOf(context), isFalse);
    expect(
      _androidTransition(context),
      _androidTransition(tester.element(find.byType(ReducedMotion))),
    );
  });

  testWidgets('should reduce animations when chosen in the app', (
    tester,
  ) async {
    final context = await _pump(tester, chosen: true);

    expect(MediaQuery.disableAnimationsOf(context), isTrue);
  });

  testWidgets('should change pages without moving when the system asks', (
    tester,
  ) async {
    final context = await _pump(tester, chosen: false, system: true);
    final transition = _androidTransition(context);
    final child = Container();

    expect(
      transition?.buildTransitions<void>(
        MaterialPageRoute<void>(builder: (_) => child),
        context,
        kAlwaysCompleteAnimation,
        kAlwaysDismissedAnimation,
        child,
      ),
      same(child),
    );
  });
}
