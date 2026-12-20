import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/book_model.dart';

// Lapisan akses data Firestore agar Provider tidak berisi detail query database.
class FirestoreService {
  // Gunakan collection "books"; instance dapat diganti saat pengujian.
  FirestoreService({FirebaseFirestore? firestore})
    : _booksCollection = (firestore ?? FirebaseFirestore.instance).collection(
        'books',
      );
  final CollectionReference<Map<String, dynamic>> _booksCollection;

  // CREATE: simpan buku baru dan biarkan Firestore membuat document ID.
  Future<void> addBook(BookModel book) async {
    await _booksCollection.add(book.toMap());
  }

  // READ: snapshots() mengirim isi collection dan setiap perubahannya secara real-time.
  Stream<QuerySnapshot<Map<String, dynamic>>> getBooksStream() {
    return _booksCollection.snapshots();
  }

  // UPDATE: ubah field pada dokumen dengan id yang sudah dimiliki buku.
  Future<void> updateBook(BookModel book) async {
    await _booksCollection.doc(book.id).update(book.toMap());
  }

  // DELETE: hapus dokumen buku berdasarkan document ID.
  Future<void> deleteBook(String id) async {
    await _booksCollection.doc(id).delete();
  }
}
