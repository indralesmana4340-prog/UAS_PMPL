import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:perpustakaan_mini/models/api_book_model.dart';
import 'package:perpustakaan_mini/providers/api_book_provider.dart';
import 'package:perpustakaan_mini/services/api_service.dart';
import 'package:perpustakaan_mini/views/list_api_page.dart';

void main() {
  testWidgets('shows the loading indicator while the catalog is loading', (
    tester,
  ) async {
    final response = Completer<List<ApiBookModel>>();
    final provider = ApiBookProvider(
      apiService: _FakeApiService(() => response.future),
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<ApiBookProvider>.value(
        value: provider,
        child: const MaterialApp(home: ListApiPage()),
      ),
    );
    await tester.pump();

    expect(provider.state, ViewState.loading);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete([]);
    await tester.pump();
  });

  testWidgets('shows the error message and retry action', (tester) async {
    final provider = ApiBookProvider(
      apiService: _FakeApiService(
        () => Future.error(StateError('network unavailable')),
      ),
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<ApiBookProvider>.value(
        value: provider,
        child: const MaterialApp(home: ListApiPage()),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Gagal memuat katalog'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}

class _FakeApiService extends ApiService {
  _FakeApiService(this._fetchBooks);

  final Future<List<ApiBookModel>> Function() _fetchBooks;

  @override
  Future<List<ApiBookModel>> fetchBooks() => _fetchBooks();
}
