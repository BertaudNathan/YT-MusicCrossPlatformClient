import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/download_quota.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_storage_choices.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../../settings/settings_fakes.dart';
import '../download_samples.dart';
import 'download_doubles.dart';

/// Deux titres gardés de 600 Mo chacun, `giveLife` lu en dernier.
DownloadDoubles _large() =>
    DownloadDoubles(
        downloads: [
          downloadOf(getLucky, status: DownloadStatus.done),
          downloadOf(
            giveLife,
            status: DownloadStatus.done,
          ).playedOn(requested.add(const Duration(hours: 1))),
        ],
      )
      ..keepAudio(getLucky, 600000000)
      ..keepAudio(giveLife, 600000000);

final class _Page {
  new([DownloadDoubles? downloads]) : downloads = downloads ?? _large();

  final DownloadDoubles downloads;
  final store = FakeSettingsStore();
  late ProviderContainer container;

  DownloadQuota get quota => container.read(downloadSettingsProvider).quota;

  Future<void> pump(
    WidgetTester tester, {
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) async {
    container = ProviderContainer(
      overrides: [
        ...downloads.overrides,
        settingsStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: ListView(children: const [DownloadStorageChoices()]),
          ),
        ),
        GoRoute(
          path: AppRoutes.downloads,
          builder: (_, _) => const Scaffold(body: Text('downloads page')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await downloads.start(tester);
  }

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('should show the space used, then the limit', (tester) async {
    final page = _Page();
    await page.pump(tester);
    expect(find.text('1.2 GB used'), findsOneWidget);

    await page.choose(tester, '2 GB');

    expect(find.text('1.2 GB used of 2 GB'), findsOneWidget);
    expect(page.quota, DownloadQuota.gb2);
    expect(page.store.savedDownloads.quota, DownloadQuota.gb2);
    expect(await page.downloads.store.all(), hasLength(2));
  });

  testWidgets('should remove nothing until a lower limit is confirmed', (
    tester,
  ) async {
    final page = _Page();
    await page.pump(tester);

    await page.choose(tester, '1 GB');
    expect(find.text('Lower the storage limit?'), findsOneWidget);
    expect(find.textContaining('1 download will be removed'), findsOneWidget);
    await page.choose(tester, 'Cancel');

    expect(page.quota, DownloadQuota.unlimited);
    expect(await page.downloads.store.all(), hasLength(2));
  });

  testWidgets('should still ask when the downloads are opening', (
    tester,
  ) async {
    final page = _Page(_large()..opening = Completer());
    await page.pump(tester);

    await page.choose(tester, '1 GB');
    expect(page.quota, DownloadQuota.unlimited);

    page.downloads.opening!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Lower the storage limit?'), findsOneWidget);
  });

  testWidgets('should remove the least recently played once confirmed', (
    tester,
  ) async {
    final page = _Page();
    await page.pump(tester);

    await page.choose(tester, '1 GB');
    await page.choose(tester, 'Lower and remove');

    expect(page.quota, DownloadQuota.gb1);
    expect(page.downloads.store.statusOf(getLucky.id), isNull);
    expect(page.downloads.store.statusOf(giveLife.id), DownloadStatus.done);
    expect(find.text('600 MB used of 1 GB'), findsOneWidget);
  });

  testWidgets('should open the downloads', (tester) async {
    final page = _Page();
    await page.pump(tester);

    await page.choose(tester, 'Storage used by downloads');

    expect(find.text('downloads page'), findsOneWidget);
  });

  testWidgets('should speak French', (tester) async {
    await _Page().pump(tester, locale: const Locale('fr'));

    expect(find.text('Limite de stockage'), findsOneWidget);
    expect(find.text('Sans limite'), findsOneWidget);
    expect(find.text('1,2 Go utilisés'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name theme', (tester) async {
      final handle = tester.ensureSemantics();
      await _Page().pump(tester, theme: theme);

      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
