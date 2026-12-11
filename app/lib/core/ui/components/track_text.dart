import 'package:material_ui/material_ui.dart';

/// Titre et artistes du titre en cours (mini-lecteur, lecteur plein écran).
class TrackText extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    this.large = false,
    super.key,
  });

  final String title;
  final String subtitle;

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
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: align,
          style: large ? text.titleMedium : text.bodySmall,
        ),
      ],
    );
  }
}
