import 'package:meta/meta.dart';

/// Ordre d'un onglet de la bibliothèque (US-LIBRARY-04).
enum LibraryOrder {
  /// Du plus récent au plus ancien, comme la bibliothèque est gardée.
  recent,

  /// Par titre, de A à Z.
  title,

  /// Par artiste, de A à Z, puis par titre ; sans artiste à la fin.
  creator,
}

/// Tri et filtre d'un onglet de la bibliothèque, sans casse ni accents.
@immutable
final class LibraryArrangement {
  const new({this.order = LibraryOrder.recent, this.query = ''});

  final LibraryOrder order;

  /// Texte cherché : chacun de ses mots doit se trouver dans le titre ou
  /// l'artiste d'un élément.
  final String query;

  /// Vrai quand des éléments peuvent être cachés.
  bool get filters => query.trim().isNotEmpty;

  /// [items], du plus récent au plus ancien, rangés et filtrés.
  List<T> apply<T>(
    List<T> items, {
    required String Function(T) title,
    String? Function(T)? creator,
  }) {
    final words = foldForSearch(query).split(' ').where((w) => w.isNotEmpty);
    final kept = [
      for (final (index, item) in items.indexed)
        if (_matches(words, '${title(item)} ${creator?.call(item) ?? ''}'))
          (index, item),
    ];
    final compare = _compare(order, title, creator);
    if (compare != null) {
      // Le tri de Dart n'est pas stable : la place garde l'ordre récent.
      kept.sort((a, b) {
        final byKey = compare(a.$2, b.$2);
        return byKey != 0 ? byKey : a.$1.compareTo(b.$1);
      });
    }
    return [for (final (_, item) in kept) item];
  }

  static bool _matches(Iterable<String> words, String text) {
    final folded = foldForSearch(text);
    return words.every(folded.contains);
  }

  static int Function(T, T)? _compare<T>(
    LibraryOrder order,
    String Function(T) title,
    String? Function(T)? creator,
  ) {
    int byTitle(T a, T b) =>
        foldForSearch(title(a)).compareTo(foldForSearch(title(b)));
    return switch (order) {
      LibraryOrder.recent => null,
      LibraryOrder.title => byTitle,
      LibraryOrder.creator => (a, b) {
        final byCreator = _compareCreators(creator?.call(a), creator?.call(b));
        return byCreator != 0 ? byCreator : byTitle(a, b);
      },
    };
  }

  static int _compareCreators(String? a, String? b) => switch ((a, b)) {
    (null, null) => 0,
    (null, _) => 1,
    (_, null) => -1,
    (final a?, final b?) => foldForSearch(a).compareTo(foldForSearch(b)),
  };
}

/// [text] en minuscules, sans accents ni espaces superflus : « Écoute » et
/// « ecoute » se valent.
String foldForSearch(String text) {
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().trim().split('')) {
    buffer.write(_unaccented[char] ?? char);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}

const _accents = {
  'a': 'àáâãäåā',
  'c': 'çćč',
  'e': 'èéêëēęě',
  'i': 'ìíîïī',
  'n': 'ñńň',
  'o': 'òóôõöøō',
  'u': 'ùúûüū',
  'y': 'ýÿ',
  's': 'śš',
  'z': 'źżž',
};

final Map<String, String> _unaccented = {
  for (final MapEntry(key: plain, value: accented) in _accents.entries)
    for (final char in accented.split('')) char: plain,
  'œ': 'oe',
  'æ': 'ae',
  'ß': 'ss',
};
