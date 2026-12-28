import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';

/// Champ de playlist refusé, avant tout envoi : mêmes règles que YouTube
/// (API YouTube Data, ressource `playlists`), traduites dans la présentation.
final class PlaylistFieldFailure extends Failure {
  const new _(super.code);

  static const titleEmpty = PlaylistFieldFailure._('playlist_title_empty');
  static const titleTooLong = PlaylistFieldFailure._('playlist_title_long');
  static const descriptionTooLong = PlaylistFieldFailure._(
    'playlist_description_long',
  );

  /// YouTube refuse les balises HTML dans le titre et la description.
  static const htmlTag = PlaylistFieldFailure._('playlist_html_tag');

  /// Ni PNG ni JPEG, ou en-tête illisible.
  static const imageFormat = PlaylistFieldFailure._('playlist_image_format');
  static const imageTooLarge = PlaylistFieldFailure._('playlist_image_large');
  static const imageNotSquare = PlaylistFieldFailure._(
    'playlist_image_not_square',
  );
}

// Une balise : « < » collé à une lettre ou à « / », jusqu'au « > ». « <3 » ou
// « 1 < 2 » restent permis.
final _htmlTag = RegExp('</?[a-zA-Z][^<>]*>');

/// Texte sans espaces autour, ou l'échec de ses règles. La longueur se
/// compte en caractères (un émoji compte pour un).
Result<String, PlaylistFieldFailure> _text(
  String raw, {
  required int max,
  required PlaylistFieldFailure tooLong,
}) {
  final text = raw.trim();
  if (text.runes.length > max) return Err(tooLong);
  if (_htmlTag.hasMatch(text)) return const Err(PlaylistFieldFailure.htmlTag);
  return Success(text);
}

/// Nom d'une playlist : de 1 à 150 caractères, sans balise HTML.
@immutable
final class PlaylistTitle {
  const new _(this.value);

  static const maxLength = 150;

  static Result<PlaylistTitle, PlaylistFieldFailure> create(String raw) {
    if (raw.trim().isEmpty) return const Err(PlaylistFieldFailure.titleEmpty);
    return _text(
      raw,
      max: maxLength,
      tooLong: PlaylistFieldFailure.titleTooLong,
    ).fold((text) => Success(PlaylistTitle._(text)), Err.new);
  }

  final String value;
}

/// Description d'une playlist : 5 000 caractères au plus, sans balise HTML ;
/// vide si elle n'en a pas.
@immutable
final class PlaylistDescription {
  const new _(this.value);

  static const maxLength = 5000;

  static const empty = PlaylistDescription._('');

  static Result<PlaylistDescription, PlaylistFieldFailure> create(String raw) =>
      _text(
        raw,
        max: maxLength,
        tooLong: PlaylistFieldFailure.descriptionTooLong,
      ).fold((text) => Success(PlaylistDescription._(text)), Err.new);

  final String value;
}

/// Ce que l'utilisateur a saisi pour créer ou modifier une playlist
/// (US-PLAYLIST-01 et 04). Une playlist est privée sauf choix contraire,
/// comme sur YouTube.
@immutable
final class PlaylistDraft {
  const new({
    required this.title,
    this.description = PlaylistDescription.empty,
    this.visibility = PlaylistVisibility.private,
    this.image,
  });

  final PlaylistTitle title;
  final PlaylistDescription description;
  final PlaylistVisibility visibility;

  /// Nouvelle image choisie, ou `null` pour garder celle de la playlist.
  final PlaylistImage? image;
}
