// lib/models/beasiswa_model.dart

/// Merepresentasikan satu objek beasiswa yang didapat dari API.
///
/// Kelas ini digunakan untuk mem-parsing data JSON dari server
/// dan mengubahnya menjadi objek Dart yang mudah digunakan di dalam aplikasi.
class BeasiswaModel {
  /// ID unik dari beasiswa.
  final int id;

  /// Judul atau nama resmi dari beasiswa.
  final String namaBeasiswa;

  /// Instansi atau organisasi yang menyelenggarakan beasiswa.
  final String penyelenggara;

  /// Penjelasan lengkap mengenai beasiswa.
  final String deskripsi;

  /// Detail persyaratan untuk mendaftar beasiswa.
  final String persyaratan;

  /// Batas waktu pendaftaran yang sudah diformat (misal: '13 Juni 2025').
  final String deadlineFormatted;

  /// URL atau tautan eksternal untuk halaman pendaftaran.
  final String linkPendaftaran;

  /// URL lengkap ke gambar poster beasiswa.
  ///
  /// Properti ini bersifat nullable (bisa bernilai null) karena
  /// data beasiswa dari API mungkin tidak menyertakan poster.
  final String? posterUrl;

  /// Konstruktor untuk membuat instance [BeasiswaModel].
  BeasiswaModel({
    required this.id,
    required this.namaBeasiswa,
    required this.penyelenggara,
    required this.deskripsi,
    required this.persyaratan,
    required this.deadlineFormatted,
    required this.linkPendaftaran,
    this.posterUrl,
  });

  /// Factory constructor untuk membuat instance [BeasiswaModel] dari data JSON.
  ///
  /// Ini adalah metode utama untuk deserialisasi data dari respons API.
  factory BeasiswaModel.fromJson(Map<String, dynamic> json) {
    return BeasiswaModel(
      // Parsing 'id' ke int dengan aman, meskipun dari JSON datang sebagai String.
      id: int.parse(json['id'].toString()),
      namaBeasiswa: json['nama_beasiswa'] as String,
      penyelenggara: json['penyelenggara'] as String,
      deskripsi: json['deskripsi'] as String,
      persyaratan: json['persyaratan'] as String,
      deadlineFormatted: json['deadline_formatted'] as String,
      linkPendaftaran: json['link_pendaftaran'] as String,
      // Mengambil 'poster_url'. Dart akan otomatis menangani nilai null dari JSON
      // karena tipe datanya sudah didefinisikan sebagai String?.
      posterUrl: json['poster_url'] as String?,
    );
  }
}
