import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quizz_app/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KontrolSoalScreen extends StatefulWidget {
  final String quizId;
  final String quizTitle;
  final int? totalAkses;
  final String? totalSoal;
  final String? type;

  const KontrolSoalScreen({
    super.key,
    required this.quizId,
    required this.quizTitle,
    this.totalAkses,
    this.totalSoal,
    this.type,
  });

  @override
  State<KontrolSoalScreen> createState() => _KontrolSoalScreenState();
}

class _KontrolSoalScreenState extends State<KontrolSoalScreen> {
  bool _isPretest = false;
  bool _isPosttest = true;
  bool _isSaving = false;
  final String _baseUrl = 'http://145.79.13.180:4000';

  @override
  void initState() {
    super.initState();
    // Initialize checkbox states based on incoming `type` from the quiz data.
    final t = widget.type?.toLowerCase();
    if (t != null) {
      if (t == 'pretest') {
        _isPretest = true;
        _isPosttest = false;
      } else if (t == 'posttest') {
        _isPosttest = true;
        _isPretest = false;
      } else if (t == 'both' || t == 'prepost' || t == 'pre_post') {
        _isPretest = true;
        _isPosttest = true;
      }
    }
  }

  void _simpanPengaturan() {
    _saveTypeToServer();
  }

  Future<void> _saveTypeToServer() async {
    // Determine type string
    String? type;
    if (_isPretest && _isPosttest) {
      type = 'both';
    } else if (_isPretest) {
      type = 'pretest';
    } else if (_isPosttest) {
      type = 'posttest';
    }

    if (type == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih setidaknya satu tipe')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final uri = Uri.parse('$_baseUrl/quizz/${widget.quizId}/type');
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final body = jsonEncode({'type': type});
      final resp = await http.patch(uri, headers: headers, body: body);

      if (resp.statusCode == 200 ||
          resp.statusCode == 201 ||
          resp.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tipe kuis berhasil diperbarui')),
        );
        // Optionally pop back to previous screen
        Navigator.pop(context, true);
      } else {
        String message = 'Gagal memperbarui tipe (status ${resp.statusCode})';
        try {
          final j = jsonDecode(resp.body);
          if (j is Map && j['message'] != null) {
            message = j['message'].toString();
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGuru,
      appBar: AppBar(
        title: Text('Kontrol: ${widget.quizTitle}'),
        backgroundColor: const Color(0xFF6A3F89),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF6A3F89),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  widget.quizTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: const Color(0xFF6A3F89),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Use real values passed from daftar kuis
                  Text(
                    'Total akses      : ${widget.totalAkses ?? 0}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Total soal         : ${widget.totalSoal ?? '0'}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Atur sebagai',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  CheckboxListTile(
                    title: const Text(
                      'Pretest',
                      style: TextStyle(color: Colors.white),
                    ),
                    value: _isPretest,
                    onChanged: (bool? value) => setState(() {
                      // make selections mutually exclusive by default
                      _isPretest = value ?? false;
                      if (_isPretest) _isPosttest = false;
                    }),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: Colors.white,
                    checkColor: const Color(0xFF6A3F89),
                  ),
                  CheckboxListTile(
                    title: const Text(
                      'Postest',
                      style: TextStyle(color: Colors.white),
                    ),
                    value: _isPosttest,
                    onChanged: (bool? value) => setState(() {
                      _isPosttest = value ?? false;
                      if (_isPosttest) _isPretest = false;
                    }),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: Colors.white,
                    checkColor: const Color(0xFF6A3F89),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 50,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'BACK',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _isSaving ? null : _simpanPengaturan,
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
                  child: _isSaving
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
