import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/routing/document_title.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations_en.dart';

import 'router_harness.dart';

Iterable<GoRoute> _pages(List<RouteBase> routes) sync* {
  for (final route in routes) {
    if (route is GoRoute) yield route;
    yield* _pages(route.routes);
  }
}

/// Dernier titre donné au navigateur.
List<String> _recordTitles(WidgetTester tester) {
  final titles = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
        titles.add((call.arguments as Map)['label'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return titles;
}

void main() {
  testWidgets('should name each page, and the first one again on return', (
    tester,
  ) async {
    final titles = _recordTitles(tester);
    final container = await pumpApp(tester, const Unauthenticated());
    expect(titles.last, 'YT Music Client');

    final router = container.read(appRouterProvider)
      ..push(AppRoutes.privacyPolicy).ignore();
    await tester.pumpAndSettle();
    expect(titles.last, 'Privacy policy – YT Music Client');

    router.pop();
    await tester.pumpAndSettle();
    expect(titles.last, 'YT Music Client');
  });

  testWidgets('should have a distinct name for every page', (tester) async {
    final container = await pumpApp(tester, const Unauthenticated());
    final routes = container.read(appRouterProvider).configuration.routes;
    final names = [
      for (final page in _pages(routes))
        if (page.path != AppRoutes.welcome && page.path != AppRoutes.starting)
          pageNameOf(page.path, AppLocalizationsEn()),
    ];

    expect(names, everyElement(isNotNull));
    expect(names.toSet(), hasLength(names.length));
  });
}
