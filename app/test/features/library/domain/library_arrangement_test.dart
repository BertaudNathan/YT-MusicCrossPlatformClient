import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/library_arrangement.dart';

typedef _Item = ({String title, String? creator});

const _items = <_Item>[
  (title: 'Random Access Memories', creator: 'Daft Punk'),
  (title: 'Écoute', creator: 'Zaz'),
  (title: 'abbey Road', creator: 'The Beatles'),
  (title: 'Untitled', creator: null),
];

List<String> _titles(LibraryArrangement arrangement) => [
  for (final item in arrangement.apply(
    _items,
    title: (item) => item.title,
    creator: (item) => item.creator,
  ))
    item.title,
];

void main() {
  group('LibraryArrangement', () {
    test('should keep the most recent first by default', () {
      expect(_titles(const LibraryArrangement()), [
        'Random Access Memories',
        'Écoute',
        'abbey Road',
        'Untitled',
      ]);
    });

    test('should sort by title, ignoring case and accents', () {
      expect(_titles(const LibraryArrangement(order: LibraryOrder.title)), [
        'abbey Road',
        'Écoute',
        'Random Access Memories',
        'Untitled',
      ]);
    });

    test('should sort by creator, those without one last', () {
      expect(_titles(const LibraryArrangement(order: LibraryOrder.creator)), [
        'Random Access Memories',
        'abbey Road',
        'Écoute',
        'Untitled',
      ]);
    });

    test('should keep the recent order between equal titles', () {
      const arrangement = LibraryArrangement(order: LibraryOrder.title);
      final sorted = arrangement.apply(const [
        'b',
        'a',
        'B',
        'A',
      ], title: (item) => item);
      expect(sorted, ['a', 'A', 'b', 'B']);
    });

    test('should keep what matches every word, ignoring case and accents', () {
      expect(_titles(const LibraryArrangement(query: '  ECOUTE  ')), [
        'Écoute',
      ]);
      expect(_titles(const LibraryArrangement(query: 'daft memories')), [
        'Random Access Memories',
      ]);
      expect(_titles(const LibraryArrangement(query: 'beatles')), [
        'abbey Road',
      ]);
      expect(_titles(const LibraryArrangement(query: 'jazz')), isEmpty);
    });

    test('should say whether it filters', () {
      expect(const LibraryArrangement(query: ' ').filters, isFalse);
      expect(const LibraryArrangement(query: 'a').filters, isTrue);
    });
  });

  group('foldForSearch', () {
    test('should drop case and accents', () {
      expect(
        foldForSearch('Ça Ôte Œuvre Straße Ñandú'),
        'ca ote oeuvre strasse nandu',
      );
    });
  });
}
