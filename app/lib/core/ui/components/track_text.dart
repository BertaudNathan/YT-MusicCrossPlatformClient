import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';

/// Titre, artistes et album du titre en cours (mini-lecteur, lecteur plein
/// écran).
class TrackText extends StatelessWidget {
  const new({
    required this.title,
    required this.credits,
    this.large = false,
    super.key,
  });

  final String title;

  /// Artistes et album, liés à leur page.
  final List<List<CreditLink>> credits;

  /// Plus grand et centré : lecteur plein écran.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final align = large ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: large
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: large ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          textAlign: align,
          style: large ? text.headlineSmall : text.titleSmall,
        ),
        CreditsText(
          credits,
          maxLines: large ? 2 : 1,
          textAlign: align,
          style: large ? text.titleMedium : text.bodySmall,
        ),
      ],
    );
  }
}
