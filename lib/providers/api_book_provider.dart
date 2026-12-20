import 'package:flutter/foundation.dart';

import '../models/api_book_model.dart';
import '../services/api_service.dart';

// loading: UI menampilkan indikator saat permintaan berjalan.
// loaded: UI menampilkan daftar buku yang berhasil diterima.
// error: UI menampilkan pesan gagal dan menyediakan aksi coba lagi.
// empty: UI memberi tahu pengguna bahwa tidak ada buku untuk ditampilkan.
enum ViewState { loading, loaded, error, empty }

// Menyimpan hasil katalog API dan memberi tahu UI setiap kali proses/data berubah.
class ApiBookProvider extends ChangeNotifier {
  // ApiService dapat diganti saat pengujian; aplikasi biasa memakai ApiService baru.
  ApiBookProvider({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  // Data dan status yang dibaca oleh ListApiPage melalui Consumer.
  List<ApiBookModel> books = [];
  ViewState state = ViewState.empty;
  Object? error;

  // Meminta data dari service, lalu memperbarui state yang dipakai oleh UI.
  Future<void> fetchApiBooks() async {
    state = ViewState.loading;
    error = null;
    // Beri tahu Consumer agar segera menampilkan tampilan loading.
    notifyListeners();

    try {
      // Service mengembalikan daftar model; tentukan state berdasarkan hasilnya.
      books = await _apiService.fetchBooks();
      state = books.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (exception) {
      // Simpan error agar halaman dapat menampilkan pesan dan tombol coba lagi.
      error = exception;
      state = ViewState.error;
    }

    // Beri tahu UI bahwa hasil permintaan sudah tersedia.
    notifyListeners();
  }
}
