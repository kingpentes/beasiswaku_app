// lib/services/beasiswa_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/beasiswa_model.dart';
import '../utils/api_constants.dart';

/// Kelas layanan untuk mengelola semua operasi terkait data beasiswa.
///
/// Menyediakan metode untuk operasi CRUD (Create, Read, Update, Delete)
/// dengan berinteraksi dengan API beasiswa di backend.
class BeasiswaService {
  /// Mengambil semua daftar beasiswa dari server.
  ///
  /// Mengembalikan `Future<List<BeasiswaModel>>` jika berhasil.
  /// Akan melempar [Exception] ([throw Exception]) jika terjadi kegagalan koneksi
  /// atau jika server mengembalikan status error, sehingga cocok digunakan
  /// dengan [FutureBuilder] yang bisa menangani state error.
  Future<List<BeasiswaModel>> getAllBeasiswa() async {
    final url = Uri.parse(ApiConstants.getBeasiswaUrl);
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          List<dynamic> beasiswaJsonList = responseData['data'];
          return beasiswaJsonList
              .map((json) => BeasiswaModel.fromJson(json))
              .toList();
        } else {
          throw Exception('Gagal mengambil data: ${responseData['message']}');
        }
      } else {
        throw Exception(
          'Gagal terhubung ke server. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      // Melempar kembali error agar bisa ditangkap oleh UI layer (FutureBuilder).
      throw Exception('Terjadi kesalahan saat mengambil data: ${e.toString()}');
    }
  }

  /// Membuat beasiswa baru di server.
  ///
  /// Menggunakan [http.MultipartRequest] untuk mengirim data teks dan file poster
  /// (jika ada) secara bersamaan.
  ///
  /// [beasiswaData] adalah Map yang berisi data teks (nama, deskripsi, dll).
  /// [posterFile] adalah file gambar opsional yang akan diunggah.
  /// Mengembalikan `Map<String, dynamic>` dari respons JSON server.
  Future<Map<String, dynamic>> createBeasiswa(
    Map<String, String> beasiswaData,
    File? posterFile,
  ) async {
    final url = Uri.parse(ApiConstants.createBeasiswaUrl);
    try {
      var request = http.MultipartRequest('POST', url);
      request.fields.addAll(beasiswaData);

      // Tambahkan file ke request hanya jika file tersebut ada.
      if (posterFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('poster', posterFile.path),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.body.isEmpty) {
        return {'status': 'error', 'message': 'Respons dari server kosong.'};
      }
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  /// Memperbarui data beasiswa yang sudah ada di server.
  ///
  /// Menggunakan [http.MultipartRequest] untuk mengakomodasi tiga skenario poster:
  /// 1. Mengunggah poster baru ([posterFile] diisi).
  /// 2. Menghapus poster yang ada ([hapusPoster] bernilai true).
  /// 3. Tidak melakukan perubahan pada poster.
  ///
  /// [id] adalah ID dari beasiswa yang akan diperbarui.
  /// [beasiswaData] adalah Map data teks yang baru.
  /// [posterFile] adalah file gambar baru yang opsional.
  /// [hapusPoster] adalah flag untuk memberi instruksi hapus poster ke server.
  Future<Map<String, dynamic>> updateBeasiswa(
    int id,
    Map<String, String> beasiswaData, {
    File? posterFile,
    bool hapusPoster = false,
  }) async {
    final url = Uri.parse(ApiConstants.updateBeasiswaUrl);
    try {
      var request = http.MultipartRequest('POST', url);

      // Tambahkan semua data teks, termasuk ID, ke dalam fields.
      request.fields['id'] = id.toString();
      request.fields.addAll(beasiswaData);

      // Logika kondisional untuk menangani file poster.
      if (posterFile != null) {
        // Skenario 1: Ada file baru yang diunggah, tambahkan ke request.
        request.files.add(
          await http.MultipartFile.fromPath('poster', posterFile.path),
        );
      } else if (hapusPoster) {
        // Skenario 2: Tidak ada file baru, tapi ada instruksi untuk menghapus.
        // Kirim field 'hapus_poster' yang akan dibaca oleh backend PHP.
        request.fields['hapus_poster'] = '1';
      }

      // Kirim request dan proses respons.
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.body.isEmpty) {
        return {'status': 'error', 'message': 'Respons dari server kosong.'};
      }
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  /// Menghapus data beasiswa dari server berdasarkan ID.
  ///
  /// Mengembalikan `Map<String, dynamic>` dari respons JSON server.
  Future<Map<String, dynamic>> deleteBeasiswa(int id) async {
    final url = Uri.parse(ApiConstants.deleteBeasiswaUrl);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'id': id}),
      );
      if (response.body.isEmpty) {
        return {'status': 'error', 'message': 'Respons dari server kosong.'};
      }
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'status': 'error',
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }
}
