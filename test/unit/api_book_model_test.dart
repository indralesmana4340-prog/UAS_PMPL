import 'package:flutter_test/flutter_test.dart';

import 'package:perpustakaan_mini/models/api_book_model.dart';

void main() {
  group('ApiBookModel.fromJson', () {
    test('parses Open Library book fields', () {
      final book = ApiBookModel.fromJson({
        'key': '/works/OL123W',
        'title': 'A Library Book',
        'authors': [
          {'name': 'A. Writer'},
          {'name': 'B. Writer'},
          {'name': null},
        ],
        'cover_id': 456,
        'description': {'value': 'A short description.'},
      });

      expect(book.workKey, '/works/OL123W');
      expect(book.title, 'A Library Book');
      expect(book.authors, ['A. Writer', 'B. Writer']);
      expect(
        book.coverUrl,
        'https://covers.openlibrary.org/b/id/456-M.jpg',
      );
      expect(book.description, 'A short description.');
    });

    test('uses defaults for absent, null, and invalid optional fields', () {
      final book = ApiBookModel.fromJson({
        'title': null,
        'authors': null,
        'cover_id': 'not-an-id',
        'description': null,
      });

      expect(book.title, 'Untitled');
      expect(book.authors, isEmpty);
      expect(book.workKey, isNull);
      expect(book.coverUrl, isNull);
      expect(book.description, isNull);
    });

    test('accepts a string description and ignores malformed authors', () {
      final book = ApiBookModel.fromJson({
        'title': 'Fallback Description',
        'authors': ['not-an-author', {'name': 7}],
        'description': 'Plain description.',
      });

      expect(book.authors, isEmpty);
      expect(book.description, 'Plain description.');
    });
  });
}
