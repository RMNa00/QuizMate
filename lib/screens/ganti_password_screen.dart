import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart'; // Pastikan nama package 'my_app'
import 'package:http/http.dart' as http;
import 'dart:convert';

class GantiPasswordScreen extends StatefulWidget {
  // Menerima email dari halaman sebelumnya
  final String email;

  const GantiPasswordScreen({super.key, required this.email});

  @override
  State<GantiPasswordScreen> createState() => _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends State<GantiPasswordScreen> {
  final _passBaruController = TextEditingController();
  final _konfirmasiPassController = TextEditingController();
  bool _obscurePassBaru = true;
  bool _obscureKonfirmasi = true;

  @override
  void dispose() {
    _passBaruController.dispose();
    _konfirmasiPassController.dispose();
    super.dispose();
  }

  final String _baseUrl = 'http://145.79.13.180:4000';

  Future<void> _simpanPasswordBaru() async {
    final passBaru = _passBaruController.text;
    final konfirmasiPass = _konfirmasiPassController.text;

    // Validasi
    if (passBaru.isEmpty || konfirmasiPass.isEmpty) {
      _showError('Semua field harus diisi.');
      return;
    }
    if (passBaru != konfirmasiPass) {
      _showError('Password baru dan konfirmasi tidak cocok.');
      return;
    }
    if (passBaru.length < 6) {
      _showError('Password minimal harus 6 karakter.');
      return;
    }

    // Panggil API PATCH /update-password
    final newPassword = passBaru;

    // Tampilkan loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final uri = Uri.parse('$_baseUrl/auth/update-password');
      final body = {'email': widget.email, 'newPassword': newPassword};

      final resp = await http.patch(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      Navigator.of(context).pop(); // tutup loading

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Berhasil'),
            content: const Text(
              'Password Anda telah berhasil diganti. Silakan login kembali.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        // Coba ambil pesan error dari response
        String message = 'Gagal mengganti password (status ${resp.statusCode})';
        try {
          final j = jsonDecode(resp.body);
          if (j is Map && j['message'] != null)
            message = j['message'].toString();
        } catch (_) {}
        _showError(message);
      }
    } catch (e) {
      Navigator.of(context).pop(); // tutup loading
      _showError('Terjadi kesalahan: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('Password Baru'),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: backgroundGradient, // Pakai background gradient Anda
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Masukkan password baru untuk akun:',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  Text(
                    widget.email, // Tampilkan email yang dikonfirmasi
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // TextField Password Baru
                  TextField(
                    controller: _passBaruController,
                    obscureText: _obscurePassBaru,
                    keyboardType: TextInputType.text,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Password Baru',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 24,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassBaru
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white54,
                        ),
                        onPressed: () {
                          setState(() => _obscurePassBaru = !_obscurePassBaru);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // TextField Konfirmasi Password Baru
                  TextField(
                    controller: _konfirmasiPassController,
                    obscureText: _obscureKonfirmasi,
                    keyboardType: TextInputType.text,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Konfirmasi Password Baru',
                      hintStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 24,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureKonfirmasi
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.white54,
                        ),
                        onPressed: () {
                          setState(
                            () => _obscureKonfirmasi = !_obscureKonfirmasi,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Tombol Simpan
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _simpanPasswordBaru,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green, // Ganti warna jadi hijau
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Simpan Password',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
