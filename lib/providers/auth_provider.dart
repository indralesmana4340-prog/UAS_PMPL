import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

// Membungkus Firebase Authentication agar halaman cukup memanggil fungsi autentikasi.
class AuthProvider extends ChangeNotifier {
  // Parameter opsional memudahkan penggantian FirebaseAuth saat pengujian.
  AuthProvider({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  // Memberi tahu AuthGate ketika pengguna masuk, keluar, atau sesi berubah.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Membuat akun baru menggunakan email dan password melalui Firebase.
  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    notifyListeners();
    return credential;
  }

  // Memvalidasi kredensial dan membuat sesi login Firebase.
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    notifyListeners();
    return credential;
  }

  // Mengakhiri sesi pengguna yang sedang aktif.
  Future<void> logout() async {
    await _firebaseAuth.signOut();
    notifyListeners();
  }
}
