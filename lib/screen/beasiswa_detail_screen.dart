// lib/screens/beasiswa_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/beasiswa_model.dart';

/// Sebuah layar yang menampilkan semua detail dari satu [BeasiswaModel].
///
/// Layar ini bersifat read-only dan menyajikan informasi seperti deskripsi,
/// persyaratan, dan menyediakan tautan untuk pendaftaran eksternal.
class BeasiswaDetailScreen extends StatelessWidget {
  /// Data beasiswa yang akan ditampilkan di layar ini.
  final BeasiswaModel beasiswa;

  const BeasiswaDetailScreen({super.key, required this.beasiswa});

  /// Mencoba membuka [urlString] di browser atau aplikasi eksternal.
  ///
  /// Menangani kasus di mana URL null atau kosong, serta menampilkan
  /// [SnackBar] jika gagal membuka URL yang valid.
  Future<void> _launchURL(BuildContext context, String? urlString) async {
    // Validasi URL sebelum mencoba membukanya.
    if (urlString != null && urlString.isNotEmpty) {
      final Uri url = Uri.parse(urlString);

      // Mencoba membuka URL. LaunchMode.externalApplication memastikan
      // URL dibuka di luar aplikasi (misalnya di Chrome atau browser default).
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        // Pengecekan 'context.mounted' adalah praktik terbaik sebelum memanggil
        // BuildContext di dalam fungsi asinkron.
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Tidak bisa membuka link: $urlString')),
          );
        }
      }
    } else {
      // Beri feedback jika link memang tidak tersedia.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link pendaftaran tidak tersedia.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    /// Flag untuk menentukan apakah link pendaftaran ada dan valid.
    /// Digunakan untuk mengaktifkan/menonaktifkan tombol pendaftaran.
    final bool isLinkAvailable = beasiswa.linkPendaftaran.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(beasiswa.namaBeasiswa)),
      body: SingleChildScrollView(
        // Tidak ada padding di sini agar gambar poster bisa membentang dari tepi ke tepi.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bagian Poster: Hanya ditampilkan jika URL poster tersedia.
            if (beasiswa.posterUrl != null && beasiswa.posterUrl!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Image.network(
                  beasiswa.posterUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  // Memberikan pengalaman pengguna yang lebih baik saat gambar sedang dimuat.
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    // Placeholder saat loading untuk menjaga layout tetap stabil.
                    return const AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  // Menampilkan placeholder jika gambar gagal dimuat.
                  errorBuilder: (context, error, stackTrace) {
                    return const AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Center(child: Text('Gagal memuat gambar.')),
                    );
                  },
                ),
              ),

            // Bagian Konten Teks: Diberi padding agar tidak menempel di tepi layar.
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Judul Beasiswa
                  Text(
                    beasiswa.namaBeasiswa,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Penyelenggara
                  Text(
                    'Diselenggarakan oleh: ${beasiswa.penyelenggara}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Informasi Deadline
                  Card(
                    color: Colors.red[50],
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.red.shade100),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Deadline: ${beasiswa.deadlineFormatted}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Detail Deskripsi
                  const Text(
                    'Deskripsi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    beasiswa.deskripsi,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Detail Persyaratan: Hanya ditampilkan jika ada isinya.
                  if (beasiswa.persyaratan.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Persyaratan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          beasiswa.persyaratan,
                          textAlign: TextAlign.justify,
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),

                  // Tombol Aksi: Kunjungi Link Pendaftaran
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Kunjungi Link Pendaftaran'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        // Warna tombol berubah menjadi abu-abu jika link tidak tersedia.
                        backgroundColor: isLinkAvailable
                            ? Theme.of(context).primaryColor
                            : Colors.grey,
                        foregroundColor: Colors.white,
                      ),
                      // Aksi 'onPressed' di-set ke null untuk menonaktifkan tombol
                      // jika link tidak tersedia.
                      onPressed: isLinkAvailable
                          ? () => _launchURL(context, beasiswa.linkPendaftaran)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
