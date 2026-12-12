import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

Future<void> _pump(WidgetTester tester, ArtworkImage artwork) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: artwork)),
      ),
    );

void main() {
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

  testWidgets('should decode the picture at the size it is shown', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      ArtworkImage(
        uri: Uri.parse('https://i.ytimg.com/vi/x/hq.jpg'),
        placeholder: Icons.music_note,
      ),
    );

    final image = tester.widget<Image>(find.byType(Image)).image;
    expect(image, isA<ResizeImage>());
    expect((image as ResizeImage).height, (AppSizes.artworkSm * 3).round());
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
}
