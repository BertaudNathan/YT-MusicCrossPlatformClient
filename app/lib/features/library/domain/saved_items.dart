import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

/// Album ou artiste enregistré dans la bibliothèque (US-LIBRARY-03), gardé
/// sur l'appareil seulement : l'API YouTube Data ne les expose pas
/// (ADR 0018). Les libellés viennent de YouTube et ne sont pas traduits.
@immutable
final class SavedItem {
  const new({
    required this.id,
    required this.title,
    required this.savedAt,
    this.subtitle,
    this.artwork,
  });

  /// Identifiant d'album ou d'artiste.
  final LibraryId id;
  final String title;

  /// Artistes d'un album.
  final String? subtitle;
  final ArtworkUrl? artwork;
  final DateTime savedAt;

  SavedItem copyWith({DateTime? savedAt}) => SavedItem(
    id: id,
    title: title,
    subtitle: subtitle,
    artwork: artwork,
    savedAt: savedAt ?? this.savedAt,
  );
}

/// Albums et artistes enregistrés, dans l'espace du compte (ADR 0006).
abstract interface class SavedItems {
  /// Éléments enregistrés dès l'abonnement, puis à chaque changement, du
  /// dernier enregistré au premier.
  Stream<List<SavedItem>> watch();

  /// Enregistre [item], ou le remonte s'il l'était déjà.
  Future<void> save(SavedItem item);

  /// Retire l'élément [id] ; sans effet s'il n'était pas enregistré.
  Future<void> remove(LibraryId id);
}
