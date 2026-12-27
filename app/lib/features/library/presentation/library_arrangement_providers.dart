import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/library/domain/library_arrangement.dart';

/// Onglets de la bibliothèque, dans leur ordre.
enum LibraryTab {
  playlists,
  albums,
  artists,
  liked,
  downloads;

  /// Ordres proposés : les playlists et les artistes n'ont pas d'artiste.
  List<LibraryOrder> get orders => switch (this) {
    playlists || artists => const [LibraryOrder.recent, LibraryOrder.title],
    albums || liked || downloads => LibraryOrder.values,
  };
}

/// Texte du filtre de la bibliothèque, commun à ses onglets ; oublié au
/// changement de compte.
final libraryQueryProvider = NotifierProvider<LibraryQuery, String>(
  LibraryQuery.new,
);

/// Texte du filtre de la bibliothèque.
class LibraryQuery extends Notifier<String> {
  @override
  String build() {
    ref.watch(readySpaceProvider.select((space) => space.account));
    return '';
  }

  /// Filtre sur [query].
  // ignore: use_setters_to_change_properties, passée à `onChanged`.
  void set(String query) => state = query;
}

/// Ordre choisi pour un onglet, le temps de la session ; oublié au
/// changement de compte.
final NotifierProviderFamily<LibraryOrderChoice, LibraryOrder, LibraryTab>
libraryOrderProvider =
    NotifierProvider.family<LibraryOrderChoice, LibraryOrder, LibraryTab>(
      LibraryOrderChoice.new,
    );

/// Ordre choisi pour l'onglet [tab].
class LibraryOrderChoice extends Notifier<LibraryOrder> {
  new(this.tab);

  final LibraryTab tab;

  @override
  LibraryOrder build() {
    ref.watch(readySpaceProvider.select((space) => space.account));
    return LibraryOrder.recent;
  }

  /// Range l'onglet dans l'ordre [order].
  // ignore: use_setters_to_change_properties, passée à `onSelected`.
  void choose(LibraryOrder order) => state = order;
}

/// Tri et filtre de l'onglet.
final ProviderFamily<LibraryArrangement, LibraryTab>
libraryArrangementProvider = Provider.family<LibraryArrangement, LibraryTab>(
  (ref, tab) => LibraryArrangement(
    order: ref.watch(libraryOrderProvider(tab)),
    query: ref.watch(libraryQueryProvider),
  ),
);
