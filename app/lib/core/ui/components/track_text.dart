import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';

/// Titre, artistes et album du titre en cours (mini-lecteur, lecteur plein
/// écran).
class TrackText extends StatelessWidget {
  const new({
    required this.title,
    required this.credits,
    this.large = false,
    this.centered = false,
    super.key,
  });

  final String title;

  /// Artistes et album, liés à leur page.
  final List<List<CreditLink>> credits;

  /// Plus grand : lecteur plein écran.
  final bool large;

  /// Centré, le titre sur deux lignes au besoin.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: centered ? 2 : 1,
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
