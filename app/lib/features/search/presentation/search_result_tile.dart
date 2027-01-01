import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/duration_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_details.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Un résultat de recherche : pochette, titre, détails et mention
/// « explicite ». Lu d'un seul tenant par les lecteurs d'écran ; le menu
/// d'[actions], à côté, reste un bouton à part.
class SearchResultTile extends StatelessWidget {
  const new({
    required this.result,
    this.onTap,
    this.actions = const [],
    this.leading,
    this.showAlbum = true,
    this.badge,
    super.key,
  });

  final SearchResult result;

  /// `null` : le résultat ne s'ouvre pas encore.
  final VoidCallback? onTap;

  /// Vide : pas de menu.
  final List<MenuAction> actions;

  /// Remplace la pochette (numéro d'un titre dans son album).
  final Widget? leading;

  /// Faux sur la page de l'album : il y serait répété.
  final bool showAlbum;

  /// État du téléchargement, après la mention « explicite ».
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return _tile(context);
    return Row(
      children: [
        Expanded(child: _tile(context)),
        ActionsMenuButton(
          label: context.l10n.queueTrackActions(result.title),
          actions: actions,
        ),
      ],
    );
  }

  Widget _tile(BuildContext context) {
    final l10n = context.l10n;
    // Liste large : les durées s'alignent au bout des lignes.
    final wide = SplitPage.isSplit(context);
    return MergeSemantics(
      child: ListTile(
        onTap: onTap,
        leading:
            leading ??
            ArtworkImage(
              uri: result.artwork?.uri,
              placeholder: _placeholderOf(result),
              round: result is ArtistResult,
            ),
        title: Text(result.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: _subtitle(context, showDuration: !wide),
        trailing: _trailing(l10n, showDuration: wide),
      ),
    );
  }

  Widget _subtitle(BuildContext context, {required bool showDuration}) =>
      switch (result) {
        final TrackResult track => CreditsText(
          trackDetails(
            context,
            track,
            showAlbum: showAlbum,
            showDuration: showDuration,
          ),
          maxLines: 2,
        ),
        _ => Text(
          resultDetails(result, context.l10n),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      };

  Widget? _trailing(AppLocalizations l10n, {required bool showDuration}) {
    final marks = [
      if (_isExplicit(result))
        Icon(Icons.explicit, semanticLabel: l10n.searchExplicitLabel),
      ?badge,
      if (result case TrackResult(:final duration?) when showDuration)
        Text(durationText(duration, l10n)),
    ];
    if (marks.isEmpty) return null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSizes.spaceXs,
      children: marks,
    );
  }

  static bool _isExplicit(SearchResult result) => switch (result) {
    TrackResult(:final explicit) || AlbumResult(:final explicit) => explicit,
    _ => false,
  };

  static IconData _placeholderOf(SearchResult result) => switch (result) {
    TrackResult(isVideo: true) => Icons.music_video,
    TrackResult() => Icons.music_note,
    AlbumResult() => Icons.album,
    ArtistResult() => Icons.person,
    PlaylistResult() => Icons.queue_music,
  };
}
