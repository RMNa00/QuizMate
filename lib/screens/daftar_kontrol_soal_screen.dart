import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/screens/kontrol_soal_screen.dart';

class DaftarKontrolSoalScreen extends StatefulWidget {
  const DaftarKontrolSoalScreen({super.key});

  @override
  State<DaftarKontrolSoalScreen> createState() =>
      _DaftarKontrolSoalScreenState();
}

class _DaftarKontrolSoalScreenState extends State<DaftarKontrolSoalScreen> {
  final String _baseUrl = 'http://145.79.13.180:4000';
  bool _loading = true;
  String? _error;
  List<dynamic> _daftarKuis = [];

  @override
  void initState() {
    super.initState();
    _fetchQuizzes();
  }

  Future<void> _fetchQuizzes() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uri = Uri.parse('$_baseUrl/quizz');
      final resp = await http.get(uri);
      if (resp.statusCode == 200) {
        final j = jsonDecode(resp.body);
        if (j is Map && j['data'] is List) {
          setState(() {
            _daftarKuis = j['data'];
          });
        } else {
          setState(() {
            _error = 'Response tidak berformat seperti yang diharapkan';
          });
        }
      } else {
        setState(() {
          _error = 'Gagal memuat kuis (status ${resp.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Terjadi kesalahan: $e';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGuru,
      appBar: AppBar(
        title: const Text('Pilih Kuis untuk Dikontrol'),
        backgroundColor: const Color(0xFF6A3F89),
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchQuizzes,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? ListView(
                  children: [
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _fetchQuizzes,
                      child: const Text('Try Again'),
                    ),
                  ],
                )
              : _daftarKuis.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 40),
                    Center(
                      child: Text(
                        'Belum ada kuis',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  itemCount: _daftarKuis.length,
                  itemBuilder: (context, index) {
                    final item = _daftarKuis[index];
                    final id = item['id']?.toString() ?? '';
                    final nama = item['nama']?.toString() ?? 'Tidak ada judul';
                    final totalAkses = item['total_akses'] is int
                        ? item['total_akses'] as int
                        : int.tryParse(
                                item['total_akses']?.toString() ?? '0',
                              ) ??
                              0;
                    final totalSoal = item['total_soal']?.toString() ?? '0';
                    final type = item['type']?.toString();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15.0),
                      color: const Color(0xFFf5b881),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: ListTile(
                        title: Text(
                          nama,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        subtitle: Text(
                          'Soal: $totalSoal • Akses: $totalAkses',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        onTap: () async {
                          final res = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => KontrolSoalScreen(
                                quizId: id,
                                quizTitle: nama,
                                totalAkses: totalAkses,
                                totalSoal: totalSoal,
                                type: type,
                              ),
                            ),
                          );
                          // If child returned true, refresh list
                          if (res == true) _fetchQuizzes();
                        },
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
