import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/ui/components/linked_text.dart';

import 'component_harness.dart';

void main() {
  group('webLinksIn', () {
    test('should find web links without their final punctuation', () {
      expect(webLinksIn('See https://a.test/x?y=1. Or (http://b.test), done'), [
        Uri.parse('https://a.test/x?y=1'),
        Uri.parse('http://b.test'),
      ]);
    });

    test('should ignore other schemes', () {
      expect(webLinksIn('javascript:alert(1) file:///etc/passwd'), isEmpty);
    });
  });

  group('LinkedText', () {
    testWidgets('should open a tapped link and keep the rest as text', (
      tester,
    ) async {
      final opened = <Uri>[];
      await pumpComponent(
        tester,
        LinkedText('Site: https://a.test/x. Bye', onOpenLink: opened.add),
      );

      expect(
        find.text('Site: https://a.test/x. Bye', findRichText: true),
        findsOneWidget,
      );
      await tester.tapOnText(find.textRange.ofSubstring('https://a.test/x'));
      await tester.tapOnText(find.textRange.ofSubstring('Bye'));

      expect(opened, [Uri.parse('https://a.test/x')]);
    });

    testWidgets('should meet the accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        LinkedText('Site: https://a.test/x', onOpenLink: (_) {}),
      );

      await expectAccessibleComponent(tester);
      handle.dispose();
    });
  });
}
