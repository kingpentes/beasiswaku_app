// lib/screens/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import '../models/beasiswa_model.dart';
import '../services/beasiswa_service.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'admin_add_edit_beasiswa_screen.dart';

/// Layar utama untuk admin setelah login.
///
/// Menampilkan daftar semua beasiswa dan menyediakan fungsionalitas CRUD:
/// - **Create:** Tombol Aksi Mengambang (FAB) untuk menambah beasiswa baru.
/// - **Read:** Menampilkan daftar beasiswa menggunakan [FutureBuilder].
/// - **Update:** Tombol edit pada setiap item untuk mengubah data beasiswa.
/// - **Delete:** Tombol hapus pada setiap item dengan dialog konfirmasi.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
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
  ///
  /// Membungkus pemanggilan service dalam `setState` akan memicu [FutureBuilder]
  /// untuk membangun ulang UI-nya sesuai dengan status Future yang baru.
  void _loadBeasiswa() {
    setState(() {
      _futureBeasiswa = _beasiswaService.getAllBeasiswa();
    });
  }

  /// Menangani proses logout admin.
  ///
  /// Membersihkan data sesi dan mengarahkan pengguna kembali ke [LoginScreen],
  /// sekaligus menghapus semua riwayat navigasi sebelumnya.
  void _handleLogout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  /// Menavigasikan ke layar tambah/edit beasiswa.
  ///
  /// Jika [beasiswa] diberikan, layar akan masuk ke mode edit. Jika null,
  /// layar akan masuk ke mode tambah. Setelah kembali dari layar tersebut,
  /// jika ada hasil `true` (menandakan ada perubahan), daftar akan dimuat ulang.
  void _navigateToAddEditScreen({BeasiswaModel? beasiswa}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AdminAddEditBeasiswaScreen(beasiswa: beasiswa),
      ),
    );

    // Pola "refresh on return": Muat ulang data jika ada perubahan.
    if (result == true && mounted) {
      _loadBeasiswa();
    }
  }

  /// Menangani proses penghapusan beasiswa, termasuk dialog konfirmasi.
  void _handleDeleteBeasiswa(int id, String namaBeasiswa) async {
    // Menampilkan dialog konfirmasi untuk mencegah penghapusan yang tidak disengaja.
    bool? confirmDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text(
            'Apakah Anda yakin ingin menghapus beasiswa "$namaBeasiswa"?\n\nTindakan ini tidak bisa dibatalkan.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    // Jika pengguna mengonfirmasi, lanjutkan dengan proses penghapusan.
    if (confirmDelete == true) {
      final result = await _beasiswaService.deleteBeasiswa(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Proses hapus selesai'),
            backgroundColor: result['status'] == 'success'
                ? Colors.green
                : Colors.red,
          ),
        );
        // Jika penghapusan di backend berhasil, muat ulang daftar beasiswa.
        if (result['status'] == 'success') {
          _loadBeasiswa();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        /// Memungkinkan pengguna untuk "pull-to-refresh" (menarik ke bawah untuk memuat ulang).
        onRefresh: () async => _loadBeasiswa(),
        child: FutureBuilder<List<BeasiswaModel>>(
          future: _futureBeasiswa,
          builder: (context, snapshot) {
            // State 1: Saat data sedang dimuat dari API.
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            // State 2: Jika terjadi error saat pengambilan data.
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
            // State 3: Jika data berhasil diambil namun kosong.
            else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'Tidak ada data beasiswa. Tekan tombol + untuk menambah.',
                ),
              );
            }
            // State 4: Jika data berhasil diambil dan tidak kosong.
            else {
              final beasiswaList = snapshot.data!;
              return ListView.builder(
                itemCount: beasiswaList.length,
                itemBuilder: (context, index) {
                  final beasiswa = beasiswaList[index];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: SizedBox(
                        width: 80,
                        height: 80,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          // Menampilkan gambar poster dengan penanganan state yang baik.
                          child:
                              beasiswa.posterUrl != null &&
                                  beasiswa.posterUrl!.isNotEmpty
                              ? Image.network(
                                  beasiswa.posterUrl!,
                                  fit: BoxFit.cover,
                                  // Menampilkan indikator loading saat gambar sedang diunduh.
                                  loadingBuilder: (context, child, progress) {
                                    return progress == null
                                        ? child
                                        : const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          );
                                  },
                                  // Menampilkan ikon jika gambar gagal dimuat.
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.grey,
                                      size: 40,
                                    );
                                  },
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
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('Deadline: ${beasiswa.deadlineFormatted}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () =>
                                _navigateToAddEditScreen(beasiswa: beasiswa),
                            tooltip: 'Edit',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _handleDeleteBeasiswa(
                              beasiswa.id,
                              beasiswa.namaBeasiswa,
                            ),
                            tooltip: 'Hapus',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEditScreen(),
        tooltip: 'Tambah Beasiswa',
        child: const Icon(Icons.add),
      ),
    );
  }
}
