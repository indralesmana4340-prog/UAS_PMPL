import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/api_book_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/book_provider.dart';
import 'views/home_crud_page.dart';
import 'views/login_register_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PerpustakaanMiniApp());
}

class PerpustakaanMiniApp extends StatelessWidget {
  const PerpustakaanMiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<BookProvider>(create: (_) => BookProvider()),
        // Membuat ApiBookProvider agar halaman katalog dapat mengakses state API.
        ChangeNotifierProvider<ApiBookProvider>(
          create: (_) => ApiBookProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Perpustakaan Mini',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authStateChanges = context.read<AuthProvider>().authStateChanges;

    return StreamBuilder(
      stream: authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Gagal memeriksa status autentikasi: ${snapshot.error}',
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return snapshot.data == null
            ? const LoginRegisterPage()
            : const HomeCrudPage();
      },
    );
  }
//perbedaan antara Future dan Stream yang diimplementasikan pada proyek

  //Future digunakan untuk menangani proses asynchronous yang mengembalikan satu nilai tunggal di masa depan.
  //Implementasinya ada pada api_service.dart menggunakan Dio.get(). 
  //Saat aplikasi meminta data katalog referensi dari API publik, 
  //aplikasi melakukan satu kali request, menunggu respon, menerima datanya, lalu proses selesai

  //Stream digunakan untuk menangani aliran data yang masuk secara terus-menerus (real-time) dari waktu ke waktu.
  //Implementasinya ada pada snapshots() Firestore di firestore_service.dart serta authStateChanges() di 
  //auth_provider.dart. Ketika ada perubahan data buku di Firestore atau perubahan status login pengguna, 
  //Stream akan memancarkan data terbaru secara otomatis ke UI tanpa perlu dipanggil ulang
}
