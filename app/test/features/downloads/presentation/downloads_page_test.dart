import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/downloads_page.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../player/presentation/player_harness.dart';
import '../../search/presentation/search_page_harness.dart'
    show expectAccessible;
import '../download_samples.dart';
import 'download_doubles.dart';

Future<PlayerDoubles> _pump(
  WidgetTester tester,
  DownloadDoubles downloads, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  final player = PlayerDoubles();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...downloads.overrides, ...player.overrides],
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DownloadsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await downloads.start(tester);
  return player;
}

DownloadDoubles _mixed() => DownloadDoubles(
  downloads: [
    downloadOf(giveLife, minutes: 2),
    downloadOf(getLucky, status: DownloadStatus.done),
  ],
);

void main() {
  testWidgets('should list the tracks in progress, then those downloaded', (
    tester,
  ) async {
    await _pump(tester, _mixed());

    expect(find.text('Downloads'), findsOneWidget);
    final inProgress = tester.getTopLeft(find.text('In progress (1)'));
    final life = tester.getTopLeft(find.text('Give Life Back to Music'));
    final done = tester.getTopLeft(find.text('Downloaded (1)'));
    final lucky = tester.getTopLeft(find.text('Get Lucky'));
    expect(
      [inProgress.dy, life.dy, done.dy, lucky.dy],
      orderedEquals(
        [
          ...[inProgress.dy, life.dy, done.dy, lucky.dy],
        ]..sort(),
      ),
    );
  });

  testWidgets('should keep the failed ones apart, to ask again', (
    tester,
  ) async {
    await _pump(
      tester,
      DownloadDoubles(
        downloads: [downloadOf(giveLife, status: DownloadStatus.failed)],
      ),
    );

    expect(find.text('Failed (1)'), findsOneWidget);
    expect(find.text('In progress (1)'), findsNothing);
  });

  testWidgets('should show the space used', (tester) async {
    final downloads = _mixed()..keepAudio(getLucky, 6200000);
    await _pump(tester, downloads);

    expect(find.text('6.2 MB used'), findsOneWidget);
  });

  testWidgets('should explain what the storage limit refused', (tester) async {
    await _pump(
      tester,
      DownloadDoubles(
        downloads: [downloadOf(giveLife, status: DownloadStatus.noRoom)],
      ),
    );

    expect(find.text('Failed (1)'), findsOneWidget);
    expect(
      find.textContaining('1 track does not fit under the storage limit'),
      findsOneWidget,
    );
  });

  testWidgets('should remove every download once confirmed', (tester) async {
    final downloads = _mixed()..keepAudio(getLucky, 6200000);
    await _pump(tester, downloads);

    await tester.tap(find.text('Remove all downloads'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 tracks will be removed'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await downloads.store.all(), hasLength(2));

    await tester.tap(find.text('Remove all downloads'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove all downloads').last);
    await tester.pumpAndSettle();

    expect(await downloads.store.all(), isEmpty);
    expect(downloads.vault.sealed, isEmpty);
    expect(find.textContaining('No downloads yet'), findsOneWidget);
  });

  testWidgets('should play a downloaded track from its section', (
    tester,
  ) async {
    await _pump(tester, _mixed());

    await tester.tap(find.text('Get Lucky'));
    await tester.pumpAndSettle();

    final queue = ProviderScope.containerOf(
      tester.element(find.byType(DownloadsPage)),
    ).read(playerControllerProvider).queue;
    expect(queue?.tracks.map((t) => t.title), ['Get Lucky']);
  });

  testWidgets('should say how to download when nothing is kept', (
    tester,
  ) async {
    await _pump(tester, DownloadDoubles());

    expect(find.textContaining('No downloads yet'), findsOneWidget);
  });

  testWidgets('should speak French', (tester) async {
    await _pump(tester, _mixed(), locale: const Locale('fr'));

    expect(find.text('Téléchargements'), findsOneWidget);
    expect(find.text('En cours (1)'), findsOneWidget);
    expect(find.text('Téléchargés (1)'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should be accessible in $name theme', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _mixed(), theme: theme);

      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
