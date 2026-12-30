import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/auth/domain/account_space.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/other_spaces_section.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../../core/routing/router_harness.dart';
import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../application/auth_fakes.dart';
import '../application/space_fakes.dart';

final SpaceId _mine = fakeSpaceOf(testAccount.id).id;
final SpaceId _other = fakeSpaceOf(otherAccount.id).id;

final class _Section {
  final files = FakeSpaceFiles()..sizes[_mine] = 10;

  void addOther() => files
    ..sizes[_other] = 12500000
    ..usedAt[_other] = DateTime(2026, 3, 12, 12);

  Future<void> pump(WidgetTester tester, {ThemeData? theme}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith(
            () => InitialAuthController(Authenticated(testAccount)),
          ),
          accountSpacesProvider.overrideWithValue(FakeAccountSpaces()),
          spaceFilesProvider.overrideWithValue(files),
          spaceDatabaseOpenerProvider.overrideWithValue(
            const NoSpaceDatabase(),
          ),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.light(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(children: const [OtherSpacesSection()]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}

final Finder _delete = find.byTooltip(
  'Delete the data of the session last used on Mar 12, 2026',
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should be absent without another session', (tester) async {
    await _Section().pump(tester);

    expect(find.byType(ListTile), findsNothing);
    expect(find.text('Other sessions on this device'), findsNothing);
  });

  testWidgets('should show the last use and size, not who', (tester) async {
    await (_Section()..addOther()).pump(tester);

    expect(find.text('Other session'), findsOneWidget);
    expect(find.text('Last used on Mar 12, 2026 · 12.5 MB'), findsOneWidget);
    expect(find.textContaining(otherAccount.name.value), findsNothing);
  });

  testWidgets('should delete it once confirmed', (tester) async {
    final s = _Section()..addOther();
    await s.pump(tester);

    await _tap(tester, _delete);
    await expectAccessible(tester);
    await _tap(tester, find.text('Cancel'));
    expect(s.files.sizes, contains(_other));
    await _tap(tester, _delete);
    await _tap(tester, find.text('Delete'));

    expect(s.files.sizes.keys, [_mine]);
    expect(find.text('Session data deleted'), findsOneWidget);
    expect(find.text('Other session'), findsNothing);
  });

  testWidgets('should tell when it was not deleted', (tester) async {
    final s = _Section()
      ..addOther()
      ..files.failure = SpaceFailure.storage;
    await s.pump(tester);

    await _tap(tester, _delete);
    await _tap(tester, find.text('Delete'));

    expect(find.text('The deletion failed. Try again.'), findsOneWidget);
    expect(find.text('Other session'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name', (tester) async {
      await (_Section()..addOther()).pump(tester, theme: theme);

      await expectAccessible(tester);
    });
  }
}
