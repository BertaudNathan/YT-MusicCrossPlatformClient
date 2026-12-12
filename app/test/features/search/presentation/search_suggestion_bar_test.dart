import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_suggestion.dart';
import 'package:ytmusic_client/features/search/presentation/search_suggestion_bar.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../application/search_fakes.dart';
import 'search_page_harness.dart';

final _suggestions = [
  SearchSuggestion(queryOf('daft punk get lucky'), recent: true),
  SearchSuggestion(queryOf('daft punk'), recent: false),
];

Future<List<SearchQuery>> _pump(
  WidgetTester tester,
  List<SearchSuggestion> suggestions, {
  ThemeData? theme,
}) async {
  final picked = <SearchQuery>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SearchSuggestionBar(suggestions: suggestions, onPick: picked.add),
      ),
    ),
  );
  return picked;
}

void main() {
  testWidgets('should show each suggestion, recent ones first', (tester) async {
    await _pump(tester, _suggestions);

    final recent = tester.getTopLeft(find.text('daft punk get lucky'));
    expect(recent.dx, lessThan(tester.getTopLeft(find.text('daft punk')).dx));
    expect(find.byIcon(Icons.history), findsOneWidget);
  });

  testWidgets('should search for the suggestion touched', (tester) async {
    final picked = await _pump(tester, _suggestions);

    await tester.tap(find.text('daft punk'));

    expect(picked, [queryOf('daft punk')]);
  });

  testWidgets('should tell screen readers which ones are recent', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _suggestions);

    expect(
      find.bySemanticsLabel('daft punk get lucky, recent search'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Suggestions'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('should take no room without suggestion', (tester) async {
    await _pump(tester, const []);

    expect(tester.getSize(find.byType(SearchSuggestionBar)).height, 0);
  });

  testWidgets('should meet the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await _pump(tester, _suggestions, theme: theme);

      await expectAccessible(tester);
    }
    handle.dispose();
  });
}
