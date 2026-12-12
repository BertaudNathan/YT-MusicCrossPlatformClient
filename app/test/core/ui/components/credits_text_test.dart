import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';

import 'component_harness.dart';

List<List<CreditLink>> _credits(List<String> opened) => [
  [
    CreditLink(
      'Daft Punk',
      onOpen: () => opened.add('daft'),
      openLabel: 'Go to artist Daft Punk',
    ),
    const CreditLink('Julian Casablancas'),
  ],
  [
    CreditLink(
      'Random Access Memories',
      onOpen: () => opened.add('ram'),
      openLabel: 'Go to album',
    ),
  ],
];

void main() {
  group('CreditsText', () {
    testWidgets('should join names with commas and groups with dots', (
      tester,
    ) async {
      await pumpComponent(tester, CreditsText(_credits([])));

      expect(
        find.text(
          'Daft Punk, Julian Casablancas · Random Access Memories',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('should open the page of a tapped name', (tester) async {
      final opened = <String>[];
      await pumpComponent(tester, CreditsText(_credits(opened)));

      await tester.tapOnText(find.textRange.ofSubstring('Random Access'));
      await tester.tapOnText(find.textRange.ofSubstring('Daft'));
      await tester.tapOnText(find.textRange.ofSubstring('Julian'));

      expect(opened, ['ram', 'daft']);
    });

    testWidgets('should be read as plain text', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(tester, CreditsText(_credits([])));

      final text = find.byType(CreditsText);
      expect(
        tester.getSemantics(text),
        isSemantics(
          label: 'Daft Punk, Julian Casablancas · Random Access Memories',
        ),
      );
      await expectAccessibleComponent(tester);
      handle.dispose();
    });

    test('should offer the links as screen reader actions', () {
      final actions = creditSemanticsActions(_credits([]));

      expect(actions.keys.map((a) => a.label), [
        'Go to artist Daft Punk',
        'Go to album',
      ]);
    });

    test('should give the plain text of the credits', () {
      expect(
        creditsPlainText(_credits([]), ' · '),
        'Daft Punk, Julian Casablancas · Random Access Memories',
      );
    });
  });
}
