import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_details.dart';

/// Un résultat de recherche : pochette, titre, détails et mention
/// « explicite ». Lu d'un seul tenant par les lecteurs d'écran.
class SearchResultTile extends StatelessWidget {
  const new({required this.result, this.onTap, super.key});

  final SearchResult result;

  /// `null` : le résultat ne s'ouvre pas encore.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: ListTile(
        onTap: onTap,
        leading: ArtworkImage(
          uri: result.artwork?.uri,
          placeholder: _placeholderOf(result),
          round: result is ArtistResult,
        ),
        title: Text(result.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          resultDetails(result, l10n),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: _isExplicit(result)
            ? Icon(Icons.explicit, semanticLabel: l10n.searchExplicitLabel)
            : null,
      ),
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
