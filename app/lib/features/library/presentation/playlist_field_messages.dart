import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Message affiché pour un champ de playlist refusé.
String playlistFieldMessage(
  PlaylistFieldFailure failure,
  AppLocalizations l10n,
) => switch (failure) {
  PlaylistFieldFailure.titleEmpty => l10n.playlistTitleEmpty,
  PlaylistFieldFailure.titleTooLong => l10n.playlistTitleTooLong,
  PlaylistFieldFailure.descriptionTooLong => l10n.playlistDescriptionTooLong,
  PlaylistFieldFailure.htmlTag => l10n.playlistHtmlTag,
  PlaylistFieldFailure.imageTooLarge => l10n.playlistImageTooLarge,
  PlaylistFieldFailure.imageNotSquare => l10n.playlistImageNotSquare,
  _ => l10n.playlistImageFormat,
};
