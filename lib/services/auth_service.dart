// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/api_constants.dart';

/// Kelas layanan yang menangani semua logika terkait autentikasi pengguna.
///
/// Mencakup proses login, registrasi, logout, manajemen sesi lokal
/// menggunakan SharedPreferences, dan komunikasi dengan API backend.
class AuthService {
  /// Mengirimkan atau memperbarui FCM token perangkat ke server.
  ///
  /// Token ini digunakan oleh server untuk mengirim notifikasi push ke perangkat ini.
  /// Ini adalah proses "fire-and-forget", di mana kita tidak secara kritis
  /// menangani responsnya, cukup mencatat jika terjadi kegagalan.
  ///
  /// [userId] adalah ID pengguna yang sedang login.
  /// [token] adalah FCM token yang didapat dari Firebase.
  Future<void> updateFcmToken(int userId, String token) async {
    // Perbaikan: Menggunakan konstanta dari ApiConstants untuk konsistensi.
    final url = Uri.parse(ApiConstants.updateFcmTokenUrl);
    try {
      await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'token': token}),
      );
      print("AuthService: FCM Token berhasil dikirim ke server.");
    } catch (e) {
      print("AuthService: Gagal mengirim FCM token ke server: $e");
    }
  }

  /// Melakukan proses login dengan mengirim email dan password ke API.
  ///
  /// Mengembalikan [Map<String, dynamic>] yang merupakan respons JSON dari server,
  /// biasanya berisi `status`, `message`, dan `user` jika berhasil.
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConstants.loginUrl),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      // Mengembalikan format error standar jika terjadi masalah koneksi.
      return {'status': 'error', 'message': 'Koneksi gagal: ${e.toString()}'};
    }
  }

  /// Melakukan proses registrasi pengguna baru.
  ///
  /// Mengirimkan `nama`, `email`, dan `password` ke API. Mengembalikan
  /// [Map<String, dynamic>] yang merupakan respons JSON dari server.
  Future<Map<String, dynamic>> register(
    String nama,
    String email,
    String password,
  ) async {
    final url = Uri.parse(ApiConstants.registerUrl);
    final body = jsonEncode({
      'nama': nama,
      'email': email,
      'password': password,
    });

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: body,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Koneksi gagal atau format respons salah: ${e.toString()}',
      };
    }
  }

  /// Menyimpan data sesi pengguna ke penyimpanan lokal setelah login berhasil.
  ///
  /// Menggunakan [SharedPreferences] untuk menyimpan status login dan data pengguna
  /// dalam format JSON string.
  Future<void> saveUserSession(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userData', jsonEncode(user.toJson()));
  }

  /// Menghapus data sesi pengguna dari penyimpanan lokal saat logout.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('userData');
  }

  /// Mendapatkan data pengguna yang sedang login dari sesi yang tersimpan.
  ///
  /// Mengembalikan objek [User] jika sesi ditemukan, atau `null` jika tidak ada
  /// pengguna yang sedang login.
  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataString = prefs.getString('userData');
    if (userDataString != null) {
      return User.fromJson(jsonDecode(userDataString));
    }
    return null;
  }
}
