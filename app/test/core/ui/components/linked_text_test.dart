import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/linked_text.dart';
import 'package:ytmusic_client/core/ui/tokens/app_palette.dart';

import 'component_harness.dart';

/// Fond du lien « https://a.test ».
Color? _background(WidgetTester tester) {
  Color? found;
  tester.widget<RichText>(find.byType(RichText)).text.visitChildren((span) {
    if (span is TextSpan && span.text == 'https://a.test') {
      found = span.style?.backgroundColor;
    }
    return true;
  });
  return found;
}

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

    testWidgets('should open each link with the keyboard, in order', (
      tester,
    ) async {
      final opened = <Uri>[];
      await pumpComponent(
        tester,
        LinkedText('https://a.test or https://b.test', onOpenLink: opened.add),
      );
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
      }

      expect(opened, [
        Uri.parse('https://a.test'),
        Uri.parse('https://b.test'),
      ]);
    });

    testWidgets('should mark the link that has the focus', (tester) async {
      await pumpComponent(
        tester,
        LinkedText('See https://a.test', onOpenLink: (_) {}),
      );
      expect(_background(tester), isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_background(tester), AppPalette.light.primary);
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
