// lib/main.dart
import 'package:beasiswaku_app/screen/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// Impor untuk Firebase
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Impor untuk halaman Anda
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Inisialisasi Firebase diperlukan di dalam handler ini karena ia berjalan
  // dalam proses (isolate) yang terpisah dari aplikasi utama.
  await Firebase.initializeApp();
  print("Menangani notifikasi di background: ${message.messageId}");
}

/// Titik masuk utama (entry point) dari keseluruhan aplikasi Flutter.
Future<void> main() async {
  // Langkah 1: Pastikan binding Flutter sudah siap.
  // Ini adalah baris wajib jika Anda melakukan `await` pada sesuatu
  // sebelum `runApp()` dipanggil.
  WidgetsFlutterBinding.ensureInitialized();

  // Langkah 2: Inisialisasi layanan Firebase.
  // `await` memastikan bahwa semua setup Firebase selesai sebelum aplikasi berjalan.
  await Firebase.initializeApp();

  // Langkah 3: Daftarkan background handler setelah Firebase diinisialisasi.
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Langkah 4: Inisialisasi data lokalisasi untuk format tanggal Bahasa Indonesia.
  await initializeDateFormatting('id_ID', null);

  // Langkah 5: Jalankan aplikasi dengan widget root [MyApp].
  runApp(const MyApp());
}

/// Widget root dari aplikasi.
///
/// Bertanggung jawab untuk mengonfigurasi properti tingkat aplikasi seperti
/// tema (theme), lokalisasi (localization), dan halaman awal (home).
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Info Beasiswa App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[50],
        // Menetapkan tema default untuk semua input field agar konsisten.
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      debugShowCheckedModeBanner: false,

      // Konfigurasi untuk mendukung lokalisasi Bahasa Indonesia,
      // penting untuk komponen seperti DatePicker.
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id', 'ID'), // Mendukung Bahasa Indonesia
      ],

      // Halaman pertama yang akan ditampilkan saat aplikasi dibuka.
      home: const SplashScreen(),
    );
  }
}
