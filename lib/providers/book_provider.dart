import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/book_model.dart';
import '../services/firestore_service.dart';

// Status proses pemuatan koleksi buku yang digunakan untuk menentukan tampilan UI.
enum BookViewState { loading, loaded, error }

// Menghubungkan data Firestore dengan UI dan menjaga stream sesuai akun yang aktif.
class BookProvider extends ChangeNotifier {
  BookProvider({
    FirebaseFirestore? firestore,
    FirestoreService? firestoreService,
    FirebaseAuth? firebaseAuth,
  }) : _firestoreService =
           firestoreService ?? FirestoreService(firestore: firestore),
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance {
    // Bersihkan data saat logout dan mulai mendengarkan koleksi saat pengguna masuk.
    _authSubscription = _firebaseAuth.authStateChanges().listen(
      (user) {
        if (user == null) {
          clearData();
        } else {
          fetchBooksStream();
        }
      },
      onError: (Object exception) {
        if (_isDisposed) return;
        error = exception;
        state = BookViewState.error;
        notifyListeners();
      },
    );
    fetchBooksStream();
  }

  final FirestoreService _firestoreService;
  final FirebaseAuth _firebaseAuth;
  // Subscription disimpan agar bisa dibatalkan saat akun berubah atau provider ditutup.
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  bool _isDisposed = false;
  int _streamGeneration = 0;
  String? _activeUserId;
  // Data dan status yang dibaca halaman beranda melalui Provider.
  List<BookModel> books = [];
  BookViewState state = BookViewState.loading;
  Object? error;

  void clearData() {
    if (_isDisposed) return;
    _streamGeneration++;
    _subscription?.cancel();
    _subscription = null;
    _activeUserId = null;
    books.clear();
    error = null;
    state = BookViewState.loading;
    notifyListeners();
  }

  // Mengambil snapshot Firestore secara real-time dan mengubah dokumen menjadi model.
  void fetchBooksStream() {
    if (_firebaseAuth.currentUser == null) {
      clearData();
      return;
    }

    final userId = _firebaseAuth.currentUser!.uid;
    if (_activeUserId == userId && _subscription != null) return;

    _streamGeneration++;
    final generation = _streamGeneration;
    _subscription?.cancel();
    _activeUserId = userId;
    books.clear();
    error = null;
    state = BookViewState.loading;
    notifyListeners();

    _subscription = _firestoreService.getBooksStream().listen(
      (snapshot) {
        // Abaikan hasil lama jika sesi atau stream telah berganti.
        if (_isDisposed || generation != _streamGeneration) return;
        books = sortBooksByBorrowedAt(
          snapshot.docs.map(
            (document) => BookModel.fromMap(document.id, document.data()),
          ),
        );
        state = BookViewState.loaded;
        error = null;
        notifyListeners();
      },
      onError: (Object exception) {
        if (_isDisposed || generation != _streamGeneration) return;
        error = exception;
        state = BookViewState.error;
        notifyListeners();
      },
    );
  }

  // Meneruskan operasi CRUD ke service khusus Firestore.
  Future<void> addBook(BookModel book) async {
    await _firestoreService.addBook(book);
  }

  Future<void> updateBook(BookModel book) async {
    await _firestoreService.updateBook(book);
  }

  Future<void> deleteBook(String id) async {
    await _firestoreService.deleteBook(id);
  }

  // Batalkan seluruh subscription agar tidak ada listener setelah halaman ditutup.
  @override
  void dispose() {
    _isDisposed = true;
    _authSubscription?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}

// Urutkan tanggal peminjaman dari yang terlama; buku tanpa tanggal diletakkan terakhir.
List<BookModel> sortBooksByBorrowedAt(Iterable<BookModel> books) {
  final sortedBooks = books.toList();
  sortedBooks.sort((first, second) {
    final firstBorrowedAt = first.borrowedAt;
    final secondBorrowedAt = second.borrowedAt;
    if (firstBorrowedAt == null) {
      return secondBorrowedAt == null ? 0 : 1;
    }
    if (secondBorrowedAt == null) return -1;
    return firstBorrowedAt.compareTo(secondBorrowedAt);
  });
  return sortedBooks;
}
