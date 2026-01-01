// lib/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:video_player/video_player.dart';

// Dependensi Proyek
import '../services/auth_service.dart';
import '../models/user_model.dart';

// Halaman Tujuan
import 'login_screen.dart';
import 'user_home_screen.dart';
import 'admin_dashboard_screen.dart';

/// Layar pembuka aplikasi yang ditampilkan saat pertama kali dibuka.
///
/// Layar ini memiliki dua tugas utama yang dijalankan secara paralel:
/// 1. Memutar video splash screen untuk branding.
/// 2. Memeriksa status login pengguna untuk menentukan halaman tujuan.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Controller untuk mengelola pemutaran video di latar belakang.
  late final VideoPlayerController _controller;

  /// Service untuk menangani logika otentikasi, seperti memeriksa sesi pengguna.
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    // Memulai seluruh proses inisialisasi saat widget pertama kali dibuat.
    _initializeAndNavigate();
  }

  /// Menginisialisasi semua kebutuhan awal aplikasi dan menavigasikan pengguna.
  ///
  /// Fungsi ini menjalankan dua proses secara bersamaan (paralel):
  /// - Mempersiapkan dan memutar video splash.
  /// - Memeriksa sesi pengguna yang ada sambil memastikan splash screen
  ///   ditampilkan selama durasi minimal untuk pengalaman pengguna yang baik.
  /// Setelah kedua proses selesai, fungsi ini akan mengarahkan pengguna
  /// ke halaman yang sesuai.
  Future<void> _initializeAndNavigate() async {
    // Bagian 1: Inisialisasi Aset Visual (Video Player)
    _controller = VideoPlayerController.asset('assets/videos/splash_video.mp4');
    // Tunggu hingga video siap untuk diputar.
    await _controller.initialize();

    // Setelah siap, putar video secara berulang dan perbarui UI.
    if (mounted) {
      setState(() {}); // Memicu build untuk menampilkan video
      _controller.play();
      _controller.setLooping(true);
    }

    // Bagian 2: Logika Aplikasi (Pengecekan Sesi & Jeda Minimal)
    // Menggunakan Records dan `.wait` untuk menjalankan dua Future secara bersamaan
    // dan menunggu keduanya selesai. Ini lebih efisien daripada menjalankannya satu per satu.
    final (user, _) = await (
      _authService
          .getCurrentUser(), // Proses 1: Cek data pengguna yang tersimpan.
      Future.delayed(
        const Duration(seconds: 5),
      ), // Proses 2: Jeda minimal 5 detik.
    ).wait;

    // Bagian 3: Navigasi
    // Pastikan widget masih ada di tree sebelum melakukan navigasi.
    if (!mounted) return;

    // Tentukan halaman tujuan berdasarkan ada atau tidaknya sesi pengguna dan perannya.
    final Widget destination = (user == null)
        ? const LoginScreen()
        : (user.role == 'admin')
        ? const AdminDashboardScreen()
        : const UserHomeScreen();

    // Pindah ke halaman tujuan dan hapus semua halaman sebelumnya dari tumpukan navigasi.
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => destination));
  }

  @override
  void dispose() {
    // Sangat penting untuk melepaskan controller video untuk membebaskan sumber daya.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        // Tampilkan video jika controller sudah siap. Jika belum, tampilkan indikator loading.
        // Ini mencegah error saat video masih dalam proses inisialisasi.
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            : const CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
      ),
    );
  }
}
