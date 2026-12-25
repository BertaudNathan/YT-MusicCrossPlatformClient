import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_form.dart';

import '../../../core/ui/components/component_harness.dart';

/// En-tête PNG carré, assez pour être accepté (pas pour être affiché).
Uint8List _png(int width, int height) => Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
  0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52, //
  0, 0, width >> 8, width & 0xFF, 0, 0, height >> 8, height & 0xFF, //
  8, 6, 0, 0, 0,
]);

final ArtworkUrl? _artwork = ArtworkUrl.parse(
  'https://i.ytimg.com/vi/a/hq.jpg',
);

final PlaylistFormInitial _existing = (
  title: 'Road trip',
  description: 'For the car',
  visibility: PlaylistVisibility.unlisted,
  artwork: _artwork,
  image: null,
);

Finder get _name => find.widgetWithText(TextFormField, 'Name');
Finder get _description => find.widgetWithText(TextFormField, 'Description');

Future<List<PlaylistDraft>> _pump(
  WidgetTester tester, {
  PlaylistFormInitial? initial,
  Future<Uint8List?> Function()? pickImage,
  Future<void> Function(PlaylistDraft draft)? onSubmit,
  ThemeData? theme,
}) async {
  final drafts = <PlaylistDraft>[];
  await pumpComponent(
    tester,
    PlaylistForm(
      initial: initial,
      pickImage: pickImage ?? () async => null,
      onSubmit: onSubmit ?? (draft) async => drafts.add(draft),
    ),
    theme: theme,
  );
  return drafts;
}

Finder get _visibility =>
    find.byType(DropdownButtonFormField<PlaylistVisibility>);

Future<void> _choose(WidgetTester tester, String visibility) async {
  await tester.ensureVisible(_visibility);
  await tester.tap(_visibility);
  await tester.pumpAndSettle();
  await tester.tap(find.text(visibility).last);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String tooltip) async {
  await tester.ensureVisible(find.byTooltip(tooltip));
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('should start empty and private when creating', (tester) async {
    await _pump(tester);

    expect(tester.widget<TextFormField>(_name).controller?.text, '');
    expect(find.text('Private'), findsOneWidget);
    expect(find.text('Only you can see it'), findsOneWidget);
    expect(find.text('Create the playlist'), findsOneWidget);
  });

  testWidgets('should offer the visibilities in a list, detailing the chosen', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(_visibility);
    await tester.pumpAndSettle();

    expect(find.text('Public'), findsOneWidget);
    expect(find.text('Unlisted'), findsOneWidget);
    expect(find.text('Anyone can find and play it'), findsNothing);
    await tester.tap(find.text('Unlisted'));
    await tester.pumpAndSettle();
    expect(find.text('Only people with its link can see it'), findsOneWidget);
    expect(find.text('Only you can see it'), findsNothing);
  });

  testWidgets('should refuse a playlist without a name', (tester) async {
    final drafts = await _pump(tester);

    await _submit(tester, 'Create the playlist');

    expect(drafts, isEmpty);
    expect(find.text('Give the playlist a name.'), findsOneWidget);
    final name = tester.widget<EditableText>(
      find.descendant(of: _name, matching: find.byType(EditableText)),
    );
    expect(name.focusNode.hasFocus, isTrue);
  });

  testWidgets('should refuse HTML tags, as YouTube does', (tester) async {
    final drafts = await _pump(tester);

    await tester.enterText(_name, 'Rock');
    await tester.enterText(_description, 'See <a href="x">here</a>');
    await _submit(tester, 'Create the playlist');

    expect(drafts, isEmpty);
    expect(find.text('HTML tags are not allowed.'), findsOneWidget);
  });

  testWidgets('should give what was typed and chosen', (tester) async {
    final drafts = await _pump(tester);

    await tester.enterText(_name, '  Road trip ');
    await tester.enterText(_description, 'For the car');
    await _choose(tester, 'Public');
    await _submit(tester, 'Create the playlist');

    final draft = drafts.single;
    expect(draft.title.value, 'Road trip');
    expect(draft.description.value, 'For the car');
    expect(draft.visibility, PlaylistVisibility.public);
    expect(draft.image, isNull);
  });

  testWidgets('should start from the playlist when editing', (tester) async {
    final drafts = await _pump(tester, initial: _existing);

    expect(tester.widget<TextFormField>(_name).controller?.text, 'Road trip');
    expect(find.text('For the car'), findsOneWidget);
    expect(
      tester.widget<ArtworkImage>(find.byType(ArtworkImage)).uri,
      _artwork?.uri,
    );
    await _submit(tester, 'Save');

    expect(drafts.single.visibility, PlaylistVisibility.unlisted);
    expect(drafts.single.image, isNull);
  });

  testWidgets('should take a chosen image, and let it go', (tester) async {
    final drafts = await _pump(tester, pickImage: () async => _png(600, 600));
    await tester.enterText(_name, 'Road trip');

    await _press(tester, 'Choose an image');
    expect(find.byTooltip('Remove the chosen image'), findsOneWidget);
    await _submit(tester, 'Create the playlist');
    expect(drafts.last.image?.mimeType, 'image/png');

    await _press(tester, 'Remove the chosen image');
    await _submit(tester, 'Create the playlist');
    expect(drafts.last.image, isNull);
  });

  testWidgets('should say why an image is refused', (tester) async {
    final drafts = await _pump(tester, pickImage: () async => _png(600, 300));
    await tester.enterText(_name, 'Road trip');

    await _press(tester, 'Choose an image');
    await _submit(tester, 'Create the playlist');

    expect(find.text('Choose a square image.'), findsOneWidget);
    expect(find.byTooltip('Remove the chosen image'), findsNothing);
    expect(drafts.single.image, isNull);
  });

  testWidgets('should keep the image when choosing is cancelled', (
    tester,
  ) async {
    await _pump(tester, initial: _existing);

    await _press(tester, 'Choose an image');

    expect(find.byType(ArtworkImage), findsOneWidget);
    expect(find.byTooltip('Remove the chosen image'), findsNothing);
  });

  testWidgets('should lay the image buttons over the image', (tester) async {
    await _pump(tester, pickImage: () async => _png(600, 600));
    await _press(tester, 'Choose an image');

    final image = tester.getRect(
      find.bySemanticsLabel('Chosen image of the playlist'),
    );
    for (final (tooltip, icon) in [
      ('Choose an image', Icons.edit),
      ('Remove the chosen image', Icons.delete_outline),
    ]) {
      final button = find.byTooltip(tooltip);
      expect(image.contains(tester.getCenter(button)), isTrue, reason: tooltip);
      expect(
        find.descendant(of: button, matching: find.byIcon(icon)),
        findsOneWidget,
      );
    }
    expect(find.text('Choose an image'), findsNothing);
  });

  testWidgets('should keep its button in sight while the fields scroll', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester);

    final button = tester.getRect(find.text('Create the playlist'));
    expect(button.bottom, lessThanOrEqualTo(480));
    expect(tester.hitTestOnBinding(button.center).path.isNotEmpty, isTrue);
    await tester.tap(find.text('Create the playlist'));
    await tester.pumpAndSettle();
    expect(find.text('Give the playlist a name.'), findsOneWidget);
  });

  testWidgets('should not send twice while saving', (tester) async {
    final saving = Completer<void>();
    var sent = 0;
    await _pump(
      tester,
      initial: _existing,
      onSubmit: (_) {
        sent++;
        return saving.future;
      },
    );

    await _submit(tester, 'Save');
    await _submit(tester, 'Save');

    expect(sent, 1);
    saving.complete();
    await tester.pumpAndSettle();
    await _submit(tester, 'Save');
    expect(sent, 2);
  });

  testWidgets('should fit text enlarged to 200 %', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await _pump(tester, initial: _existing);
    await tester.ensureVisible(find.text('Save'));

    expect(tester.takeException(), isNull);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light()),
    ('dark', AppTheme.dark()),
  ]) {
    testWidgets('should meet accessibility guidelines ($name)', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, initial: _existing, theme: theme);
      await _press(tester, 'Choose an image');

      await expectAccessibleComponent(tester);
      handle.dispose();
    });
  }
}
