import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

void main() {
  testWidgets('should be announced as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: SectionHeader('Theme')),
      ),
    );

    expect(
      tester.getSemantics(find.text('Theme')),
      matchesSemantics(label: 'Theme', isHeader: true),
    );
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('should stay readable at twice the text size', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(body: SectionHeader('A rather long section title')),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
