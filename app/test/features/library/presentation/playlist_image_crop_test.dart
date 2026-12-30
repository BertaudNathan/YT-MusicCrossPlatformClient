import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/infrastructure/square_image_cropper.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_image_crop.dart';

import '../../../core/ui/components/component_harness.dart';

final PreparedImage _wide = (
  bytes: Uint8List.fromList([1, 2, 3]),
  width: 200,
  height: 100,
);

final class _Cropper implements SquareImageCropper {
  new({this.prepared});

  final PreparedImage? prepared;
  final crops = <SquareCrop>[];

  @override
  int get maxPreparedSide => 2048;

  @override
  int get maxSide => 1200;

  @override
  Future<PreparedImage?> prepare(Uint8List picked) async => prepared;

  @override
  Future<Uint8List?> crop(PreparedImage image, SquareCrop crop) async {
    crops.add(crop);
    return Uint8List.fromList([9, 9]);
  }
}

/// Ouvre le recadrage d'une image large ; sa réponse est dans `answer`.
final class _Host {
  Object? answer = 'open';

  Future<void> open(WidgetTester tester, {ThemeData? theme}) async {
    await pumpComponent(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await showSquareCrop(context, _wide),
          child: const Text('Open'),
        ),
      ),
      theme: theme,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(
    find.text(label).evaluate().isEmpty
        ? find.byTooltip(label)
        : find.text(label),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('squareCropOf', () {
    test('should keep the square the viewport shows, in image pixels', () {
      final centered = Matrix4.translationValues(-160, 0, 0);
      final zoomed = Matrix4.translationValues(-480, -160, 0)
        ..scaleByDouble(2, 2, 1, 1);

      expect(
        squareCropOf(
          width: 200,
          height: 100,
          viewport: 320,
          transform: centered,
        ),
        (left: 50, top: 0, side: 100),
      );
      expect(
        squareCropOf(width: 200, height: 100, viewport: 320, transform: zoomed),
        (left: 75, top: 25, side: 50),
      );
    });
  });

  group('showSquareCrop', () {
    testWidgets('should start from the middle of the image', (tester) async {
      final host = _Host();
      await host.open(tester);

      expect(find.text('Crop the image'), findsOneWidget);
      await _press(tester, 'Use this image');

      expect(host.answer, (left: 50, top: 0, side: 100));
    });

    testWidgets('should move the image with the buttons', (tester) async {
      final host = _Host();
      await host.open(tester);

      await _press(tester, 'Move the image right');
      await _press(tester, 'Use this image');
      final (left: right, top: _, side: _) = host.answer! as SquareCrop;

      await host.open(tester);
      await _press(tester, 'Move the image left');
      await _press(tester, 'Use this image');
      final (:left, top: _, side: _) = host.answer! as SquareCrop;

      // L'image va à droite : le carré gardé montre plus de sa gauche.
      expect(right, lessThan(50));
      expect(left, greaterThan(50));
    });

    testWidgets('should stop at the edges of the image', (tester) async {
      final host = _Host();
      await host.open(tester);

      for (var i = 0; i < 12; i++) {
        await _press(tester, 'Move the image left');
        await _press(tester, 'Move the image up');
      }
      await _press(tester, 'Use this image');

      expect(host.answer, (left: 100, top: 0, side: 100));
    });

    testWidgets('should fit a small screen in large text', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await _Host().open(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('should zoom in and out around the middle', (tester) async {
      final host = _Host();
      await host.open(tester);

      await _press(tester, 'Zoom in');
      await _press(tester, 'Use this image');

      expect(host.answer, (left: 60, top: 10, side: 80));
    });

    testWidgets('should not zoom out past the whole image', (tester) async {
      final host = _Host();
      await host.open(tester);

      await _press(tester, 'Zoom out');
      await _press(tester, 'Use this image');

      expect(host.answer, (left: 50, top: 0, side: 100));
    });

    testWidgets('should give nothing when cancelled or closed', (tester) async {
      final host = _Host();
      await host.open(tester);
      await _press(tester, 'Cancel');
      expect(host.answer, isNull);

      host.answer = 'open';
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(host.answer, isNull);
    });

    for (final (name, theme) in [
      ('light', AppTheme.light()),
      ('dark', AppTheme.dark()),
    ]) {
      testWidgets('should meet accessibility guidelines ($name)', (
        tester,
      ) async {
        await _Host().open(tester, theme: theme);

        await expectAccessibleComponent(tester);
      });
    }
  });

  group('pickSquareImage', () {
    Future<Object?> pick(
      WidgetTester tester, {
      required Uint8List? picked,
      required _Cropper cropper,
      bool confirm = true,
    }) async {
      Object? answer = 'open';
      await pumpComponent(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => answer = await pickSquareImage(
              context,
              pick: () async => picked,
              cropper: cropper,
            ),
            child: const Text('Open'),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      if (find.text('Crop the image').evaluate().isNotEmpty) {
        await _press(tester, confirm ? 'Use this image' : 'Cancel');
      }
      return answer;
    }

    testWidgets('should crop the picked photo', (tester) async {
      final cropper = _Cropper(prepared: _wide);

      final answer = await pick(
        tester,
        picked: Uint8List.fromList([1]),
        cropper: cropper,
      );

      expect(answer, [9, 9]);
      expect(cropper.crops, [(left: 50, top: 0, side: 100)]);
    });

    testWidgets('should give nothing when no photo or no crop', (tester) async {
      final cropper = _Cropper(prepared: _wide);

      expect(await pick(tester, picked: null, cropper: cropper), isNull);
      expect(
        await pick(
          tester,
          picked: Uint8List.fromList([1]),
          cropper: cropper,
          confirm: false,
        ),
        isNull,
      );
      expect(cropper.crops, isEmpty);
    });

    testWidgets('should hand over an unreadable photo, to say why', (
      tester,
    ) async {
      final answer = await pick(
        tester,
        picked: Uint8List.fromList([7]),
        cropper: _Cropper(),
      );

      expect(answer, [7]);
    });
  });
}
