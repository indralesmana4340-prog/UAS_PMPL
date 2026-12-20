import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan_mini/models/book_model.dart';
import 'package:perpustakaan_mini/providers/book_provider.dart';

void main() {
  group('BookModel', () {
    test('converts to a Firestore map', () {
      final borrowedAt = DateTime.utc(2025, 3, 10, 12);
      const availableBook = BookModel(
        id: 'book-1',
        title: 'Flutter',
        author: 'A. Writer',
        status: 'Tersedia',
        borrower: '',
      );
      final borrowedBook = BookModel(
        id: 'book-2',
        title: 'Databases',
        author: 'B. Writer',
        status: 'Dipinjam',
        borrower: 'Reader',
        borrowedAt: borrowedAt,
      );

      expect(availableBook.toMap()['borrowedAt'], isNull);
      expect(borrowedBook.toMap(), {
        'title': 'Databases',
        'author': 'B. Writer',
        'status': 'Dipinjam',
        'borrower': 'Reader',
        'borrowedAt': Timestamp.fromDate(borrowedAt),
      });
    });

    test('parses maps including Firestore Timestamp values', () {
      final borrowedAt = DateTime.utc(2025, 3, 10, 12);
      final book = BookModel.fromMap('book-1', {
        'title': 'Flutter',
        'author': 'A. Writer',
        'status': 'Dipinjam',
        'borrower': 'Reader',
        'borrowedAt': Timestamp.fromDate(borrowedAt),
      });

      expect(book.id, 'book-1');
      expect(book.borrowedAt?.toUtc(), borrowedAt);
    });
  });

  test('sorts borrowed books client-side by borrowedAt, with nulls last', () {
    final oldest = DateTime.utc(2025, 1, 1);
    final newest = DateTime.utc(2025, 1, 3);
    final books = sortBooksByBorrowedAt([
      BookModel(
        id: 'newest',
        title: 'Newest',
        author: '',
        status: 'Dipinjam',
        borrower: '',
        borrowedAt: newest,
      ),
      const BookModel(
        id: 'no-date',
        title: 'No date',
        author: '',
        status: 'Tersedia',
        borrower: '',
      ),
      BookModel(
        id: 'oldest',
        title: 'Oldest',
        author: '',
        status: 'Dipinjam',
        borrower: '',
        borrowedAt: oldest,
      ),
    ]);

    expect(books.map((book) => book.id), ['oldest', 'newest', 'no-date']);
  });
}
