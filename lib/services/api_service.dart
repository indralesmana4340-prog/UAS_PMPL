import 'package:dio/dio.dart';

import '../models/api_book_model.dart';

class ApiService {
  // Dio bisa disediakan dari luar, misalnya untuk pengujian; jika tidak, buat Dio baru.
  ApiService({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  // Mengambil daftar buku fiction dari Open Library dan mengubahnya menjadi model.
  Future<List<ApiBookModel>> fetchBooks() async {
    // GET adalah satu permintaan asynchronous; await menunggu respons API.
    final response = await _dio.get<Map<String, dynamic>>(
      'https://openlibrary.org/subjects/fiction.json?limit=15',
    );
    final works = response.data?['works'];

    // Hentikan proses dengan error yang jelas jika bentuk respons tidak sesuai.
    if (works is! List) {
      throw const FormatException('Invalid response: expected a works list.');
    }

    // Filter objek buku yang valid, lalu parsing setiap JSON lewat ApiBookModel.
    return works
        .whereType<Map<String, dynamic>>()
        .map(ApiBookModel.fromJson)
        .toList();
  }
}
