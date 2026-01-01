// lib/screens/admin_add_edit_beasiswa_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../models/beasiswa_model.dart';
import '../../services/beasiswa_service.dart';

/// Sebuah layar untuk menambah beasiswa baru atau mengedit beasiswa yang sudah ada.
///
/// Mode layar ('Tambah' atau 'Edit') ditentukan oleh apakah [beasiswa]
/// diteruskan ke konstruktor. Jika [beasiswa] null, layar akan berada dalam mode 'Tambah'.
class AdminAddEditBeasiswaScreen extends StatefulWidget {
  /// Data beasiswa yang ada jika dalam mode edit. Null jika dalam mode tambah.
  final BeasiswaModel? beasiswa;

  const AdminAddEditBeasiswaScreen({super.key, this.beasiswa});

  @override
  State<AdminAddEditBeasiswaScreen> createState() =>
      _AdminAddEditBeasiswaScreenState();
}

class _AdminAddEditBeasiswaScreenState
    extends State<AdminAddEditBeasiswaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _beasiswaService = BeasiswaService();
  bool _isLoading = false;

  // Controllers untuk setiap field input teks.
  late TextEditingController _namaController;
  late TextEditingController _penyelenggaraController;
  late TextEditingController _deskripsiController;
  late TextEditingController _persyaratanController;
  late TextEditingController _deadlineController;
  late TextEditingController _linkController;
  DateTime? _selectedDate;

  // Variabel state untuk menangani logika poster/gambar.
  /// Menyimpan file gambar yang BARU dipilih oleh pengguna dari galeri.
  File? _posterFile;

  /// Menyimpan URL poster yang sudah ada (saat dalam mode edit).
  String? _existingPosterUrl;

  /// Flag untuk menandai jika pengguna ingin menghapus poster yang sudah ada.
  bool _isPosterRemoved = false;

  /// Getter untuk memeriksa apakah layar sedang dalam mode edit.
  bool get _isEditing => widget.beasiswa != null;

  @override
  void initState() {
    super.initState();
    // Inisialisasi semua controller dengan data yang ada jika dalam mode edit.
    _namaController = TextEditingController(
      text: widget.beasiswa?.namaBeasiswa ?? '',
    );
    _penyelenggaraController = TextEditingController(
      text: widget.beasiswa?.penyelenggara ?? '',
    );
    _deskripsiController = TextEditingController(
      text: widget.beasiswa?.deskripsi ?? '',
    );
    _persyaratanController = TextEditingController(
      text: widget.beasiswa?.persyaratan ?? '',
    );
    _linkController = TextEditingController(
      text: widget.beasiswa?.linkPendaftaran ?? '',
    );

    // Logika inisialisasi untuk tanggal dan state poster.
    if (_isEditing) {
      _existingPosterUrl = widget.beasiswa!.posterUrl;
      try {
        // Coba parsing tanggal dari format yang ditampilkan di UI.
        _selectedDate = DateFormat(
          'd MMMM yyyy',
          'id_ID',
        ).parse(widget.beasiswa!.deadlineFormatted);
      } catch (e) {
        // Jika parsing gagal, gunakan tanggal hari ini sebagai fallback.
        _selectedDate = DateTime.now();
      }
    } else {
      _selectedDate = DateTime.now();
    }
    // Controller deadline selalu menggunakan format 'yyyy-MM-dd' untuk dikirim ke API.
    _deadlineController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(_selectedDate!),
    );
  }

  /// Membuka galeri untuk memilih gambar poster.
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _posterFile = File(pickedFile.path);
        // Jika pengguna memilih gambar baru, maka niat untuk menghapus gambar lama dibatalkan.
        _isPosterRemoved = false;
      });
    }
  }

  /// Menangani aksi untuk menghapus poster yang sedang ditampilkan.
  void _removePoster() {
    setState(() {
      _posterFile = null; // Hapus file baru yang mungkin sudah dipilih.
      _isPosterRemoved =
          true; // Tandai bahwa poster lama (jika ada) harus dihapus.
    });
  }

  /// Menangani logika utama saat tombol 'SIMPAN' ditekan.
  ///
  /// Memvalidasi form, memanggil service yang sesuai (create atau update),
  /// dan menampilkan hasilnya kepada pengguna.
  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Siapkan data teks yang akan dikirim ke API.
      Map<String, String> beasiswaData = {
        'nama_beasiswa': _namaController.text,
        'penyelenggara': _penyelenggaraController.text,
        'deskripsi': _deskripsiController.text,
        'persyaratan': _persyaratanController.text,
        'deadline': _deadlineController.text,
        'link_pendaftaran': _linkController.text,
      };

      Map<String, dynamic> result;

      // Tentukan service mana yang harus dipanggil berdasarkan mode layar.
      if (_isEditing) {
        result = await _beasiswaService.updateBeasiswa(
          widget.beasiswa!.id,
          beasiswaData,
          posterFile: _posterFile,
          hapusPoster: _isPosterRemoved,
        );
      } else {
        result = await _beasiswaService.createBeasiswa(
          beasiswaData,
          _posterFile,
        );
      }

      // Pastikan widget masih ada di tree sebelum melanjutkan.
      if (!mounted) return;

      setState(() => _isLoading = false);

      // Tampilkan hasil operasi menggunakan SnackBar.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Proses simpan selesai.'),
          backgroundColor: result['status'] == 'success'
              ? Colors.green
              : Colors.red,
        ),
      );

      // Jika sukses, kembali ke layar sebelumnya dan kirim sinyal 'true' untuk refresh.
      if (result['status'] == 'success') {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  void dispose() {
    // Selalu dispose controller untuk menghindari kebocoran memori.
    _namaController.dispose();
    _penyelenggaraController.dispose();
    _deskripsiController.dispose();
    _persyaratanController.dispose();
    _deadlineController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  /// Membangun bagian UI untuk menampilkan, memilih, dan menghapus poster.
  Widget _buildPosterSection() {
    bool hasExistingImage =
        _existingPosterUrl != null && _existingPosterUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Poster Beasiswa", style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            // Logika untuk menampilkan preview gambar:
            // 1. Prioritaskan file BARU yang dipilih pengguna.
            child: _posterFile != null
                ? Image.file(
                    _posterFile!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  )
                // 2. Jika tidak ada, tampilkan gambar LAMA jika ada DAN tidak ditandai untuk dihapus.
                : (hasExistingImage && !_isPosterRemoved)
                ? Image.network(
                    _existingPosterUrl!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  )
                // 3. Jika tidak ada keduanya, tampilkan placeholder.
                : const Text(
                    "Tidak ada poster",
                    style: TextStyle(color: Colors.grey),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.image),
              label: const Text("Pilih Gambar"),
              onPressed: _pickImage,
            ),
            // Tombol 'Hapus' hanya muncul jika ada gambar lama dan belum dihapus.
            if (hasExistingImage && !_isPosterRemoved) ...[
              const SizedBox(width: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text("Hapus"),
                onPressed: _removePoster,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// Menampilkan dialog pemilih tanggal (date picker).
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _deadlineController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Beasiswa' : 'Tambah Beasiswa Baru'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Tampilkan bagian UI untuk poster.
              _buildPosterSection(),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Kumpulan field input teks.
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(labelText: 'Nama Beasiswa'),
                validator: (v) =>
                    v!.isEmpty ? 'Nama beasiswa tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _penyelenggaraController,
                decoration: const InputDecoration(labelText: 'Penyelenggara'),
                validator: (v) =>
                    v!.isEmpty ? 'Penyelenggara tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deskripsiController,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 5,
                validator: (v) =>
                    v!.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _persyaratanController,
                decoration: const InputDecoration(labelText: 'Persyaratan'),
                maxLines: 5,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _linkController,
                decoration: const InputDecoration(
                  labelText: 'Link Pendaftaran',
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _deadlineController,
                decoration: const InputDecoration(
                  labelText: 'Deadline',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('SIMPAN'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
