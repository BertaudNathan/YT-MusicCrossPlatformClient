import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_creations.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_track_ratings.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Ce que dit une modification en attente, pour la montrer (US-OFFLINE-06).
typedef PendingChangeLabel = ({IconData icon, String text});

/// Description de [change] dans la langue de l'app ; une modification
/// illisible est dite telle.
PendingChangeLabel pendingChangeLabelOf(
  AppLocalizations l10n,
  PendingChange change,
) {
  if (change.operation == playlistCreationOperation) {
    final pending = pendingPlaylistOf(change);
    return pending == null
        ? _unknown(l10n)
        : (
            icon: Icons.playlist_add,
            text: l10n.pendingChangeCreatePlaylist(pending.draft.title.value),
          );
  }
  final edit = playlistEditOf(change);
  return edit == null ? _ratingLabel(l10n, change) : _editLabel(l10n, edit);
}

PendingChangeLabel _editLabel(AppLocalizations l10n, PlaylistEdit edit) {
  switch (edit) {
    case PlaylistUpdate(:final draft):
      return (
        icon: Icons.edit_outlined,
        text: l10n.pendingChangeUpdatePlaylist(draft.title.value),
      );
    case PlaylistDeletion(:final title):
      return (
        icon: Icons.playlist_remove,
        text: l10n.pendingChangeDeletePlaylist(title),
      );
    case PlaylistAddition(:final title, :final track):
      return (
        icon: Icons.playlist_add,
        text: l10n.pendingChangeAddToPlaylist(track.title, title),
      );
    case PlaylistRemoval(:final title, :final track):
      return (
        icon: Icons.remove_circle_outline,
        text: l10n.pendingChangeRemoveFromPlaylist(track.title, title),
      );
    case PlaylistMove(:final title, :final track):
      return (
        icon: Icons.swap_vert,
        text: l10n.pendingChangeMoveInPlaylist(track.title, title),
      );
  }
}

PendingChangeLabel _ratingLabel(AppLocalizations l10n, PendingChange change) {
  final rating = change.operation == trackRatingOperation
      ? trackRatingOf(change)
      : null;
  return switch (rating) {
    TrackRating(liked: true, :final track) => (
      icon: Icons.favorite,
      text: l10n.pendingChangeLike(track.title),
    ),
    TrackRating(liked: false, :final track) => (
      icon: Icons.heart_broken_outlined,
      text: l10n.pendingChangeUnlike(track.title),
    ),
    null => _unknown(l10n),
  };
}

PendingChangeLabel _unknown(AppLocalizations l10n) =>
    (icon: Icons.help_outline, text: l10n.pendingChangeUnknown);
