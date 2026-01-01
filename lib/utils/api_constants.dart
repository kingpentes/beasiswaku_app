// lib/utils/api_constants.dart

/// Kelas utilitas untuk menyimpan semua konstanta terkait endpoint API.
///
/// Mengumpulkan semua URL dalam satu file seperti ini memudahkan pengelolaan
/// dan perubahan alamat server di masa depan tanpa harus mengubahnya di banyak tempat.
class ApiConstants {
  /// Alamat dasar (base URL) dari server API backend.
  /// Ganti alamat IP ini sesuai dengan alamat IP lokal komputer Anda.
  static const String baseUrl = 'http://192.168.1.64/joki/api_beasiswa';

  // --- Endpoint Autentikasi ---

  /// Endpoint untuk proses login pengguna.
  static const String loginUrl = '$baseUrl/login.php';

  /// Endpoint untuk registrasi pengguna baru.
  static const String registerUrl = '$baseUrl/register.php';

  /// Endpoint untuk memperbarui FCM token pengguna.
  static const String updateFcmTokenUrl = '$baseUrl/update_fcm_token.php';

  // --- Endpoint Beasiswa (CRUD) ---

  /// Endpoint untuk mendapatkan semua data beasiswa.
  static const String getBeasiswaUrl = '$baseUrl/get_beasiswa.php';

  /// Endpoint untuk membuat data beasiswa baru.
  static const String createBeasiswaUrl = '$baseUrl/create_beasiswa.php';

  /// Endpoint untuk memperbarui data beasiswa yang ada.
  static const String updateBeasiswaUrl = '$baseUrl/update_beasiswa.php';

  /// Endpoint untuk menghapus data beasiswa.
  static const String deleteBeasiswaUrl = '$baseUrl/delete_beasiswa.php';
}
