// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../services/notification_service.dart'; // Layanan untuk notifikasi

import 'register_screen.dart';
import 'admin_dashboard_screen.dart';
import 'user_home_screen.dart';

/// Layar untuk proses autentikasi pengguna.
///
/// Menyediakan form untuk email dan password, serta menangani logika
/// login, penyimpanan sesi, dan registrasi token notifikasi (FCM).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  /// Menangani alur proses login saat tombol ditekan.
  ///
  /// Proses ini mencakup beberapa langkah penting:
  /// 1. Memvalidasi input form.
  /// 2. Memanggil service autentikasi untuk verifikasi kredensial.
  /// 3. Jika berhasil:
  ///    a. Menyimpan data sesi pengguna secara lokal.
  ///    b. Menginisialisasi layanan notifikasi dan mengirim token FCM perangkat ke backend.
  ///    c. Menampilkan pesan selamat datang.
  ///    d. Mengarahkan pengguna ke layar yang sesuai berdasarkan perannya ('admin' atau 'user').
  /// 4. Jika gagal, menampilkan pesan error.
  void _handleLogin() async {
    // 1. Validasi form
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // 2. Panggil service login
      final result = await _authService.login(
        _emailController.text,
        _passwordController.text,
      );

      // Pastikan widget masih ada sebelum melanjutkan.
      if (!mounted) return;

      // 3. Proses jika login berhasil
      if (result['status'] == 'success') {
        final user = User.fromJson(result['user']);
        // 3a. Simpan sesi pengguna
        await _authService.saveUserSession(user);

        // 3b. Alur registrasi token notifikasi
        try {
          final notificationService = NotificationService();
          // Meminta izin & menginisialisasi listener notifikasi
          await notificationService.initialize();
          // Mendapatkan token unik perangkat
          final fcmToken = await notificationService.getFcmToken();

          if (fcmToken != null) {
            print("FCM Token Perangkat Ini: $fcmToken");
            // Mengirim token ke backend agar perangkat ini bisa menerima notifikasi.
            await _authService.updateFcmToken(user.id, fcmToken);
          }
        } catch (e) {
          // Jika setup notifikasi gagal, proses login tetap lanjut.
          // Kegagalan ini tidak boleh menghentikan pengguna untuk masuk ke aplikasi.
          print("Error saat setup notifikasi: $e");
        }

        // 3c. Tampilkan pesan selamat datang
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Login berhasil! Selamat datang ${user.nama}'),
            backgroundColor: Colors.green,
          ),
        );

        // 3d. Navigasi berdasarkan peran (role) pengguna
        if (user.role == 'admin') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const UserHomeScreen()),
          );
        }
      } else {
        // 4. Proses jika login gagal
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Login Gagal!'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ... (Kode UI Anda di sini, tidak ada perubahan yang diperlukan)
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) =>
                    v!.isEmpty ? 'Email tidak boleh kosong' : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) =>
                    v!.isEmpty ? 'Password tidak boleh kosong' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleLogin,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Color.fromARGB(255, 255, 7, 7),
                          strokeWidth: 3.0,
                        ),
                      )
                    : const Text('Login'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                child: const Text('Belum punya akun? Daftar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
