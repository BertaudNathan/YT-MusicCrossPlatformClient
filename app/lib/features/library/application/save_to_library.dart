import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';

/// Enregistre un album ou un artiste dans la bibliothèque (US-LIBRARY-03),
/// tout de suite, même hors-ligne.
final class SaveToLibrary {
  const new(this._saved, this._clock);

  final SavedItems _saved;
  final Clock _clock;

  Future<void> call({
    required LibraryId id,
    required String title,
    String? subtitle,
    ArtworkUrl? artwork,
  }) => _saved.save(
    SavedItem(
      id: id,
      title: title,
      subtitle: subtitle,
      artwork: artwork,
      savedAt: _clock.now(),
    ),
  );
}

/// Retire un album ou un artiste de la bibliothèque (US-LIBRARY-03).
final class RemoveFromLibrary {
  const new(this._saved);

  final SavedItems _saved;

  Future<void> call(LibraryId id) => _saved.remove(id);
}

/// Suit les albums et artistes enregistrés, du dernier au premier.
final class WatchSavedItems {
  const new(this._saved);

  final SavedItems _saved;

  Stream<List<SavedItem>> call() => _saved.watch();
}
