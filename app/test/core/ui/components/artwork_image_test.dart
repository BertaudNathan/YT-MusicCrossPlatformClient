import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/artwork_images.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

Future<void> _pump(WidgetTester tester, ArtworkImage artwork) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: artwork)),
      ),
    );

ArtworkImage _picture(double size) => ArtworkImage(
  uri: Uri.parse('https://i.ytimg.com/vi/x/hq.jpg'),
  placeholder: Icons.music_note,
  size: size,
);

int? _decodedHeight(WidgetTester tester) {
  final image = tester.widget<Image>(find.byType(Image)).image;
  return image is ResizeImage ? image.height : null;
}

void main() {
  testWidgets('should show first an image kept on the device', (tester) async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    await _pump(
      tester,
      ArtworkImage(
        uri: Uri.parse('https://i.ytimg.com/vi/x/hq.jpg'),
        bytes: bytes,
        placeholder: Icons.album,
      ),
    );

    final image = tester.widget<Image>(find.byType(Image)).image;
    expect(image, isA<ResizeImage>());
    final memory = (image as ResizeImage).imageProvider;
    expect(memory, isA<MemoryImage>());
    expect((memory as MemoryImage).bytes, bytes);
  });

  testWidgets('should show the placeholder without a picture', (tester) async {
    await _pump(
      tester,
      const ArtworkImage(uri: null, placeholder: Icons.album),
    );

    expect(find.byIcon(Icons.album), findsOneWidget);
    expect(
      tester.getSize(find.byType(ArtworkImage)),
      const Size.square(AppSizes.artworkSm),
    );
  });

  testWidgets('should fall back to the placeholder when loading fails', (
    tester,
  ) async {
    await _pump(
      tester,
      ArtworkImage(
        uri: Uri.parse('https://i.ytimg.com/vi/x/hq.jpg'),
        placeholder: Icons.music_note,
        round: true,
      ),
    );
    await tester.pumpAndSettle();

    // Les tests refusent tout accès réseau : l'image échoue toujours.
    expect(find.byIcon(Icons.music_note), findsOneWidget);
    expect(find.byType(ClipOval), findsOneWidget);
  });

  testWidgets('should decode the picture just above the size it is shown', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pump(tester, _picture(AppSizes.artworkSm));

    // 56 dp × 3 = 168 px, arrondi à la puissance de deux supérieure.
    expect(_decodedHeight(tester), 256);
  });

  testWidgets('should not decode again while its size changes a little', (
    tester,
  ) async {
    // Téléphone courant : le lecteur plein écran passe de 364 à 215 dp
    // quand la file se déplie. Un passage de puissance de deux reste
    // possible ailleurs : l'ancienne image reste alors affichée.
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await _pump(tester, _picture(364));
    final before = _decodedHeight(tester);

    await _pump(tester, _picture(215));

    expect(_decodedHeight(tester), before);
  });

  testWidgets('should keep the last picture while the next one loads', (
    tester,
  ) async {
    await _pump(tester, _picture(AppSizes.artworkSm));

    expect(tester.widget<Image>(find.byType(Image)).gaplessPlayback, isTrue);
  });

  testWidgets('should be hidden from screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const ArtworkImage(uri: null, placeholder: Icons.album),
    );

    expect(find.bySemanticsLabel(RegExp('album')), findsNothing);
    expect(find.byType(ExcludeSemantics), findsWidgets);
    handle.dispose();
  });

  testWidgets('should load the picture from the images of the app', (
    tester,
  ) async {
    final asked = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: ArtworkImages(
          imageOf: (uri) {
            asked.add(uri);
            return NetworkImage('$uri');
          },
          child: Center(child: _picture(AppSizes.artworkSm)),
        ),
      ),
    );

    expect(asked, [Uri.parse('https://i.ytimg.com/vi/x/hq.jpg')]);
    expect(_decodedHeight(tester), isNotNull, reason: 'still resized');
  });
}
