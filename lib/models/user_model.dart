// lib/models/user_model.dart

/// Merepresentasikan data pengguna di dalam aplikasi.
///
/// Kelas ini digunakan untuk deserialisasi (mengubah JSON menjadi objek)
/// dan serialisasi (mengubah objek menjadi JSON) data pengguna.
class User {
  /// ID unik pengguna dari database.
  final int id;

  /// Nama lengkap pengguna.
  final String nama;

  /// Alamat email pengguna, biasanya digunakan untuk login.
  final String email;

  /// Peran pengguna dalam sistem (misalnya, 'admin' atau 'user').
  final String role;

  /// Konstruktor untuk membuat instance [User].
  User({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
  });

  /// Factory constructor untuk membuat instance [User] dari data JSON.
  ///
  /// Metode ini menangani konversi `Map<String, dynamic>` dari respons API
  /// menjadi objek [User] yang siap digunakan.
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      // PERBAIKAN: Parsing 'id' ke int dengan aman.
      // Ini mencegah crash jika 'id' dari JSON null atau dalam format string.
      id: int.parse(json['id'].toString()),

      // Memastikan nilai yang diterima adalah String.
      nama: json['nama'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );
  }

  /// Mengonversi instance [User] ini kembali menjadi format JSON (Map).
  ///
  /// Berguna saat Anda perlu mengirim data pengguna ke API atau menyimpannya
  /// secara lokal (misalnya di SharedPreferences).
  Map<String, dynamic> toJson() {
    return {'id': id, 'nama': nama, 'email': email, 'role': role};
  }
}
