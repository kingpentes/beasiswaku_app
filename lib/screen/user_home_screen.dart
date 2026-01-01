// lib/screens/user_home_screen.dart
import 'package:flutter/material.dart';
import '../models/beasiswa_model.dart';
import '../services/beasiswa_service.dart';
import 'beasiswa_detail_screen.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

/// Layar utama yang dilihat oleh pengguna (non-admin) setelah login.
///
/// Menampilkan daftar semua beasiswa yang tersedia dan memungkinkan pengguna
/// untuk melihat detail dari setiap beasiswa.
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final BeasiswaService _beasiswaService = BeasiswaService();
  final AuthService _authService = AuthService();

  /// State untuk menampung proses pengambilan data beasiswa dari API.
  /// Digunakan oleh [FutureBuilder] untuk membangun UI secara asinkron.
  late Future<List<BeasiswaModel>> _futureBeasiswa;

  @override
  void initState() {
    super.initState();
    _loadBeasiswa();
  }

  /// Memulai atau memuat ulang proses pengambilan data beasiswa dari service.
  void _loadBeasiswa() {
    setState(() {
      _futureBeasiswa = _beasiswaService.getAllBeasiswa();
    });
  }

  /// Menangani proses logout pengguna.
  void _handleLogout() async {
    await _authService.logout();
    if (mounted) {
      // Kembali ke layar login dan hapus semua riwayat navigasi.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Beasiswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        /// Memungkinkan pengguna untuk "pull-to-refresh" untuk memuat ulang data.
        onRefresh: () async => _loadBeasiswa(),
        child: FutureBuilder<List<BeasiswaModel>>(
          future: _futureBeasiswa,
          builder: (context, snapshot) {
            // State 1: Saat data sedang dimuat.
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            // State 2: Jika terjadi error.
            else if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error: ${snapshot.error}\n\nCoba refresh halaman.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            // State 3: Jika data kosong.
            else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text('Tidak ada data beasiswa saat ini.'),
              );
            }
            // State 4: Jika data berhasil dimuat.
            else {
              final beasiswaList = snapshot.data!;
              return ListView.builder(
                itemCount: beasiswaList.length,
                itemBuilder: (context, index) {
                  final beasiswa = beasiswaList[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      leading: SizedBox(
                        width: 80,
                        height: 80,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          // Menampilkan gambar poster dengan penanganan state yang baik.
                          child:
                              (beasiswa.posterUrl != null &&
                                  beasiswa.posterUrl!.isNotEmpty)
                              ? Image.network(
                                  beasiswa.posterUrl!,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, progress) =>
                                      progress == null
                                      ? child
                                      : const Center(
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.image_not_supported,
                                        color: Colors.grey,
                                        size: 40,
                                      ),
                                )
                              // Placeholder jika tidak ada URL poster.
                              : Container(
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.school,
                                    color: Colors.grey,
                                    size: 40,
                                  ),
                                ),
                        ),
                      ),
                      title: Text(
                        beasiswa.namaBeasiswa,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            beasiswa.penyelenggara,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text('Deadline: ${beasiswa.deadlineFormatted}'),
                        ],
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // Navigasi ke layar detail saat item di-tap.
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                BeasiswaDetailScreen(beasiswa: beasiswa),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
    );
  }
}
