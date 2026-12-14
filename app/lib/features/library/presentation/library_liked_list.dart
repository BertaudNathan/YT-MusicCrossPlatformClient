import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/features/search/presentation/track_actions.dart';

/// Titres aimés, du plus récent au plus ancien : « Lire » les lit tous,
/// un titre touché les lit à partir de lui ; chacun peut être lu ensuite
/// ou ajouté à la file, comme dans les résultats de recherche.
class LibraryLikedList extends ConsumerWidget {
  const new({required this.tracks, super.key});

  final List<LikedTrack> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = [for (final track in tracks) ?trackResultOf(track)];
    if (results.isEmpty) {
      return StateMessage(
        icon: Icons.favorite_border,
        message: context.l10n.libraryNoLikedTracks,
      );
    }
    final actions = trackActionsOn(context, ref, results);
    return readableWidth(
      ListView.builder(
        itemCount: results.length + 1,
        itemBuilder: (context, index) => index == 0
            ? Center(
                child: AppButton(
                  label: context.l10n.libraryPlayLikedButton,
                  onPressed: () => actions.play(results.first),
                ),
              )
            : trackTileOf(context, actions, results[index - 1]),
      ),
    );
  }
}

/// Titre aimé, lisible comme un résultat du catalogue. L'API YouTube Data
/// ne distingue pas titre et clip : il est présenté comme un titre.
TrackResult? trackResultOf(LikedTrack track) =>
    CatalogId.create(CatalogKind.track, track.id.value).fold(
      (id) => TrackResult(
        id: id,
        title: track.title,
        isVideo: false,
        artists: track.artists,
        duration: track.duration,
        artwork: track.artwork,
      ),
      (_) => null,
    );
