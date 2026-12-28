import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// Artistes et album de [track], liés à leur page.
List<List<CreditLink>> creditsOfTrack(
  BuildContext context,
  QueuedTrack track,
) => trackCredits(context, artists: track.artists, album: track.album);

/// « Voir l'album », « Voir l'artiste » de [track].
List<MenuAction> pageActionsOfTrack(BuildContext context, QueuedTrack track) =>
    trackPageActions(context, artists: track.artists, album: track.album);
