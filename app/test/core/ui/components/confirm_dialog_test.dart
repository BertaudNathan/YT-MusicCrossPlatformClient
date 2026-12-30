import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';

final String _long = List.filled(
  12,
  'All of this is deleted for good.',
).join(' ');

void _smallScreenLargeText(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// Rien n'est coupé : le texte a sa hauteur entière et se fait défiler.
void _expectWholeText(WidgetTester tester, String text) {
  expect(
    find.ancestor(of: find.text(text), matching: find.byType(Scrollable)),
    findsOneWidget,
  );
  final shown = tester.renderObject<RenderParagraph>(find.text(text));
  final whole = shown.getMaxIntrinsicHeight(shown.size.width);
  expect(shown.size.height, moreOrLessEquals(whole, epsilon: 1));
  expect(tester.takeException(), isNull);
}

final class _Host {
  new({this.message = 'Your session is removed from this device.'});

  final String message;
  bool? answer;

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => answer = await showConfirmDialog(
              context,
              title: 'Sign out?',
              message: message,
              confirmLabel: 'Sign out',
              cancelLabel: 'Cancel',
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );

  Future<void> open(WidgetTester tester) async {
    await pump(tester);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }
}

void main() {
  group('showConfirmDialog', () {
    testWidgets('should show the title and message', (tester) async {
      await _Host().open(tester);

      expect(find.text('Sign out?'), findsOneWidget);
      expect(
        find.text('Your session is removed from this device.'),
        findsOneWidget,
      );
    });

    testWidgets('should scroll a long message in large text', (tester) async {
      _smallScreenLargeText(tester);
      await _Host(message: _long).open(tester);

      _expectWholeText(tester, _long);
      expect(find.text('Cancel').hitTestable(), findsOneWidget);
    });

    testWidgets('should answer true when confirmed', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(host.answer, isTrue);
      expect(find.text('Sign out?'), findsNothing);
    });

    testWidgets('should answer false when cancelled', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(host.answer, isFalse);
    });

    testWidgets('should answer false when dismissed outside', (tester) async {
      final host = _Host();
      await host.open(tester);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(host.answer, isFalse);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _Host().open(tester);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('showConfirmWithOptionDialog', () {
    Future<void> close(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('should leave the option unchecked by default', (tester) async {
      await _openWithOption(tester, (_) {});

      expect(find.text('Also delete my data'), findsOneWidget);
      expect(find.text('12.5 MB used.'), findsOneWidget);
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
    });

    testWidgets('should keep the option in reach in large text', (
      tester,
    ) async {
      _smallScreenLargeText(tester);
      await _openWithOption(tester, (_) {}, message: _long);

      _expectWholeText(tester, _long);
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(find.byType(Checkbox).hitTestable(), findsOneWidget);
    });

    testWidgets('should confirm without the option', (tester) async {
      ConfirmChoice? choice;
      await _openWithOption(tester, (c) => choice = c);

      await close(tester, 'Sign out');

      expect(choice, (option: false));
    });

    testWidgets('should confirm with the option once checked', (tester) async {
      ConfirmChoice? choice;
      await _openWithOption(tester, (c) => choice = c);

      await tester.tap(find.text('Also delete my data'));
      await tester.pump();
      await close(tester, 'Sign out');

      expect(choice, (option: true));
    });

    testWidgets('should answer nothing when cancelled', (tester) async {
      ConfirmChoice? choice = (option: true);
      await _openWithOption(tester, (c) => choice = c);

      await tester.tap(find.text('Also delete my data'));
      await tester.pump();
      await close(tester, 'Cancel');

      expect(choice, isNull);
    });

    testWidgets('should meet accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _openWithOption(tester, (_) {});

      expect(
        tester.semantics.find(find.byType(Checkbox)),
        isSemantics(
          label: 'Also delete my data\n12.5 MB used.',
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}

Future<void> _openWithOption(
  WidgetTester tester,
  void Function(ConfirmChoice?) onAnswer, {
  String message = 'Your session is removed.',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => onAnswer(
              await showConfirmWithOptionDialog(
                context,
                title: 'Sign out?',
                message: message,
                confirmLabel: 'Sign out',
                cancelLabel: 'Cancel',
                optionLabel: 'Also delete my data',
                optionDetail: '12.5 MB used.',
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}
