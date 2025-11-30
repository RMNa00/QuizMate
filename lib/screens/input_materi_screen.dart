import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quizz_app/constants.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InputMateriScreen extends StatefulWidget {
  const InputMateriScreen({super.key});

  @override
  State<InputMateriScreen> createState() => _InputMateriScreenState();
}

class _InputMateriScreenState extends State<InputMateriScreen> {
  final _namaMateriController = TextEditingController();
  final _judulController = TextEditingController();
  final _materiController = TextEditingController();

  PlatformFile? _pickedFile;
  bool _isUploading = false;
  final String _baseUrl = 'http://145.79.13.180:4000';

  @override
  void dispose() {
    _namaMateriController.dispose();
    _judulController.dispose();
    _materiController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (_isUploading) return;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result != null) {
        setState(() => _pickedFile = result.files.first);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error memilih file: $e')));
    }
  }

  Future<void> _simpanMateri() async {
    final nama = _namaMateriController.text.trim();
    if (nama.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama Materi harus diisi')));
      return;
    }

    setState(() => _isUploading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/materi/add'),
      );

      // Isi field
      request.fields['nama'] = nama;
      request.fields['subNama'] = _judulController.text.trim();
      request.fields['detailMateri'] = _materiController.text.trim();

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Tambahkan file jika ada
      if (_pickedFile != null) {
        if (_pickedFile!.path != null) {
          final file = await http.MultipartFile.fromPath(
            'file',
            _pickedFile!.path!,
          );
          request.files.add(file);
        } else if (_pickedFile!.bytes != null) {
          final file = http.MultipartFile.fromBytes(
            'file',
            _pickedFile!.bytes!,
            filename: _pickedFile!.name,
          );
          request.files.add(file);
        }
      }

      final streamedResponse = await request.send();
      final respStr = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Materi berhasil dibuat')));
        if (mounted) Navigator.pop(context, true);
      } else {
        String message =
            'Gagal membuat materi (status ${streamedResponse.statusCode})';
        try {
          final json = jsonDecode(respStr);
          if (json is Map) {
            message = json['message'] ?? json['msg'] ?? message;
          }
        } catch (_) {}
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _batal() {
    if (!_isUploading) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFileSelected = _pickedFile != null;

    return Scaffold(
      backgroundColor: bgGuru,
      appBar: AppBar(
        title: const Text('Input Materi'),
        backgroundColor: const Color(0xFF6A3F89),
        foregroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: _batal),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),

            // Nama Materi
            const Text(
              'Nama Materi:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _namaMateriController,
              enabled: !_isUploading,
              decoration: InputDecoration(
                hintText: 'Misal: Sejarah Indonesia Bab 1',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16.0),
              ),
            ),
            const SizedBox(height: 30),

            // Upload File
            const Text(
              'Sumber Materi:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _pickFile,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload File PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade50,
                foregroundColor: Colors.blue.shade700,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            if (isFileSelected)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'File terpilih: ${_pickedFile!.name}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.green),
                ),
              ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                '-- ATAU --',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 20),

            // Input Manual
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(15.0),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ketik Manual:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _judulController,
                    enabled: !isFileSelected && !_isUploading,
                    decoration: InputDecoration(
                      hintText: 'Masukkan judul (opsional)',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(12.0),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _materiController,
                    maxLines: 8,
                    enabled: !isFileSelected && !_isUploading,
                    decoration: InputDecoration(
                      hintText: 'Masukkan materi ...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.0),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(12.0),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Tombol Aksi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _isUploading ? null : _batal,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.grey[700],
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 50,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: const Text(
                    'Batal',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton(
                  onPressed: _isUploading ? null : _simpanMateri,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 50,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: _isUploading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'OK',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
