import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/api_book_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/book_provider.dart';
import 'views/home_crud_page.dart';
import 'views/login_register_page.dart';

// Titik masuk aplikasi: siapkan Flutter dan Firebase sebelum membuat widget apa pun.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase harus siap sebelum Provider atau halaman membaca layanan Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PerpustakaanMiniApp());
}

// Mengatur tema aplikasi dan menyediakan state bersama untuk halaman-halamannya.
class PerpustakaanMiniApp extends StatelessWidget {
  const PerpustakaanMiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Status login, koleksi Firestore, dan katalog API dipakai lintas halaman.
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<BookProvider>(create: (_) => BookProvider()),
        ChangeNotifierProvider<ApiBookProvider>(
          create: (_) => ApiBookProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Perpustakaan Mini',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        // AuthGate memilih halaman login atau beranda berdasarkan status pengguna.
        home: const AuthGate(),
      ),
    );
  }
}

// Menjaga halaman yang tampil tetap sesuai perubahan status autentikasi Firebase.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Stream ini memancarkan perubahan login/logout tanpa perlu memeriksa manual.
    final authStateChanges = context.read<AuthProvider>().authStateChanges;

    return StreamBuilder(
      stream: authStateChanges,
      builder: (context, snapshot) {
        // Tampilkan masalah autentikasi secara jelas, bukan halaman kosong.
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Gagal memeriksa status autentikasi: ${snapshot.error}',
              ),
            ),
          );
        }
        // Tunggu Firebase memeriksa sesi tersimpan sebelum memilih halaman.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Pengguna tanpa sesi diarahkan ke login; pengguna yang masuk ke beranda.
        return snapshot.data == null
            ? const LoginRegisterPage()
            : const HomeCrudPage();
      },
    );
  }
}

// Future dipakai ApiService untuk satu permintaan katalog yang selesai dengan satu hasil.
// Stream dipakai Firestore dan Firebase Auth untuk terus mengirim perubahan data/status.
