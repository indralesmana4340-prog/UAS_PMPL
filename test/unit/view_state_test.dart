import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:perpustakaan_mini/models/api_book_model.dart';
import 'package:perpustakaan_mini/providers/api_book_provider.dart';
import 'package:perpustakaan_mini/services/api_service.dart';

void main() {
  group('ApiBookProvider state transitions', () {
    test('moves from loading to loaded when books are returned', () async {
      final response = Completer<List<ApiBookModel>>();
      final provider = ApiBookProvider(
        apiService: _FakeApiService(() => response.future),
      );
      addTearDown(provider.dispose);

      final request = provider.fetchApiBooks();
      expect(provider.state, ViewState.loading);

      response.complete([
        const ApiBookModel(title: 'Test Book', authors: []),
      ]);
      await request;

      expect(provider.state, ViewState.loaded);
      expect(provider.books.single.title, 'Test Book');
      expect(provider.error, isNull);
    });

    test('moves to empty when no books are returned', () async {
      final provider = ApiBookProvider(
        apiService: _FakeApiService(() async => []),
      );
      addTearDown(provider.dispose);

      await provider.fetchApiBooks();

      expect(provider.state, ViewState.empty);
      expect(provider.books, isEmpty);
    });

    test('moves to error and retains the exception on failure', () async {
      final failure = StateError('network unavailable');
      final provider = ApiBookProvider(
        apiService: _FakeApiService(() => Future.error(failure)),
      );
      addTearDown(provider.dispose);

      await provider.fetchApiBooks();

      expect(provider.state, ViewState.error);
      expect(provider.error, same(failure));
    });
  });
}

class _FakeApiService extends ApiService {
  _FakeApiService(this._fetchBooks);

  final Future<List<ApiBookModel>> Function() _fetchBooks;

  @override
  Future<List<ApiBookModel>> fetchBooks() => _fetchBooks();
}
