// lib/services/notification_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';

/// Kelas layanan untuk mengelola semua interaksi dengan Firebase Cloud Messaging (FCM).
///
/// Service ini bertanggung jawab untuk inisialisasi, meminta izin,
/// dan mendapatkan token unik perangkat untuk notifikasi push.
class NotificationService {
  /// Instance utama dari Firebase Messaging.
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  /// Menginisialisasi listener notifikasi dan meminta izin dari pengguna.
  ///
  /// Fungsi ini harus dipanggil saat aplikasi memulai atau setelah pengguna login
  /// untuk memastikan aplikasi siap menerima notifikasi.
  Future<void> initialize() async {
    // 1. Meminta izin dari pengguna untuk menampilkan notifikasi.
    // Ini adalah langkah wajib untuk iOS dan praktik yang baik untuk Android.
    await _fcm.requestPermission();

    // 2. Menyiapkan listener untuk notifikasi yang diterima saat aplikasi
    // sedang dibuka dan berjalan di foreground (terlihat di layar).
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Menerima notifikasi di foreground!');
      if (message.notification != null) {
        print('Judul: ${message.notification!.title}');
        print('Isi: ${message.notification!.body}');

        // CATATAN: Di sini adalah tempat yang tepat untuk menampilkan notifikasi
        // kustom di dalam aplikasi, seperti dialog, banner, atau SnackBar,
        // karena notifikasi foreground tidak muncul di system tray secara default.
      }
    });
  }

  /// Mendapatkan FCM Token unik untuk perangkat ini.
  ///
  /// Token ini adalah alamat yang digunakan oleh server backend untuk mengirim
  /// notifikasi push ke perangkat spesifik ini. Token ini harus dikirim
  /// dan disimpan di database server Anda.
  ///
  /// Mengembalikan [String] token jika berhasil, atau `null` jika gagal.
  Future<String?> getFcmToken() async {
    try {
      final token = await _fcm.getToken();
      return token;
    } catch (e) {
      print("Gagal mendapatkan FCM token: $e");
      return null;
    }
  }
}
