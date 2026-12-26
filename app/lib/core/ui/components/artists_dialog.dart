import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Artistes d'un titre, une ligne chacun avec sa photo et son nom : toucher
/// une ligne ferme la fenêtre et ouvre la page de l'artiste ([onOpen], avec
/// son identifiant). Seuls les artistes qui ont une page sont listés ; la
/// photo, gardée avec le titre, s'affiche hors-ligne si son image est en
/// cache, sinon un pictogramme la remplace.
Future<void> showArtistsDialog(
  BuildContext context, {
  required List<Credit> artists,
  required void Function(String id) onOpen,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(context.l10n.trackArtistsTitle),
    contentPadding: const EdgeInsets.symmetric(vertical: AppSizes.spaceSm),
    content: SingleChildScrollView(
      child: ListBody(
        children: [
          for (final artist in artists)
            if (artist.pageId case final id?)
              _ArtistRow(
                artist: artist,
                onTap: () {
                  Navigator.of(context).pop();
                  onOpen(id);
                },
              ),
        ],
      ),
    ),
    actions: [
      AppButton(
        label: context.l10n.dialogClose,
        onPressed: () => Navigator.of(context).pop(),
        variant: AppButtonVariant.text,
      ),
    ],
  ),
);

class _ArtistRow extends StatelessWidget {
  const new({required this.artist, required this.onTap});

  final Credit artist;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: ArtworkImage(
      uri: artist.artwork?.uri,
      placeholder: Icons.person,
      round: true,
    ),
    title: Text(artist.name),
    onTap: onTap,
  );
}
