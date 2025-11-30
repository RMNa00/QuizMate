import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/models/db_connection.dart';
import 'package:quizz_app/screens/detail_materi_screen.dart';

class DaftarMateriScreen extends StatefulWidget {
  const DaftarMateriScreen({super.key});

  @override
  State<DaftarMateriScreen> createState() => _DaftarMateriScreenState();
}

class _DaftarMateriScreenState extends State<DaftarMateriScreen> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _daftarMateri = [];

  final String _baseUrl = 'http://145.79.13.180:4000';

  @override
  void initState() {
    super.initState();
    _fetchMateri();
  }

  Future<void> _fetchMateri() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final uri = Uri.parse('$_baseUrl/materi');
      final resp = await http.get(uri);
      if (resp.statusCode != 200) {
        setState(() {
          _error = 'Gagal memuat materi (status ${resp.statusCode})';
          _isLoading = false;
        });
        return;
      }

      final jsonBody = jsonDecode(resp.body);
      final data = jsonBody is Map ? jsonBody['data'] : null;
      if (data is List) {
        _daftarMateri = data
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
      } else {
        _daftarMateri = [];
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _error = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  String _friendlyDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGuru,
      appBar: AppBar(
        title: const Text('Daftar Materi'),
        backgroundColor: const Color(0xFF6A3F89),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, style: const TextStyle(color: Colors.black)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _fetchMateri,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              )
            : _daftarMateri.isEmpty
            ? const Center(child: Text('Belum ada materi'))
            : ListView.builder(
                itemCount: _daftarMateri.length,
                itemBuilder: (context, index) {
                  final m = _daftarMateri[index];
                  final id = m['id']?.toString() ?? '';
                  final nama = m['nama']?.toString() ?? 'Tanpa Judul';
                  final subNama = (m['subNama'] as String?)?.trim() ?? '';
                  final file = (m['file'] as String?) ?? '';
                  final created = _friendlyDate(m['createdAt']?.toString());

                  return Card(
                    margin: const EdgeInsets.only(bottom: 15.0),
                    color: const Color(0xFFea9d9f),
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
                        '${subNama.isNotEmpty ? '$subNama · ' : ''}${created.isNotEmpty ? created : ''}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: file.isNotEmpty
                          ? const Icon(Icons.attach_file, color: Colors.white)
                          : null,
                      onTap: () async {
                        final materiObj = Materi(
                          id: id,
                          nama: nama,
                          file: file.isNotEmpty ? file : null,
                          subNama: subNama.isNotEmpty ? subNama : null,
                          detailMateri: m['detailMateri']?.toString(),
                          createdAt: m['createdAt']?.toString(),
                        );

                        print('Materi dipilih id=$id nama=$nama file=$file');

                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailMateriScreen(materi: materiObj),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}