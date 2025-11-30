import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/models/db_connection.dart';
import 'package:quizz_app/screens/detail_riwayat_screen.dart'; // Halaman detail (langkah 3)
import 'package:shared_preferences/shared_preferences.dart';

class DaftarRiwayatScreen extends StatefulWidget {
  const DaftarRiwayatScreen({super.key});

  @override
  State<DaftarRiwayatScreen> createState() => _DaftarRiwayatScreenState();
}

class _DaftarRiwayatScreenState extends State<DaftarRiwayatScreen> {
  bool _isLoading = true;
  String? _error;
  List<RiwayatKuis> _riwayatList = [];
  final String _baseUrl = 'http://145.79.13.180:4000';

  @override
  void initState() {
    super.initState();
    _fetchRiwayat();
  }

  Future<void> _fetchRiwayat() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id') ?? '1';
      // final userId = '1';

      final uri = Uri.parse('$_baseUrl/hasil/history/$userId');
      final resp = await http.get(uri);
      if (resp.statusCode != 200) {
        throw Exception('Status ${resp.statusCode}');
      }

      final j = jsonDecode(resp.body);
      final data = j is Map ? j['data'] : null;

      List<RiwayatKuis> list = [];
      if (data is List) {
        for (final e in data) {
          final map = Map<String, dynamic>.from(e);
          list.add(_riwayatFromJsonMap(map));
        }
      } else if (data is Map) {
        list.add(_riwayatFromJsonMap(Map<String, dynamic>.from(data)));
      }

      _riwayatList = list;
    } catch (e) {
      _error = 'Tidak Ada Riwayat';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  RiwayatKuis _riwayatFromJsonMap(Map<String, dynamic> m) {
    // Map backend fields to RiwayatKuis model
    final judul = (m['nama_kuis'] ?? m['judul'] ?? '').toString();
    final skor = int.tryParse((m['skor'] ?? m['score'] ?? '0').toString()) ?? 0;
    final benar =
        int.tryParse((m['jawaban_benar'] ?? m['benar'] ?? '0').toString()) ?? 0;
    final salah =
        int.tryParse((m['jawaban_salah'] ?? m['salah'] ?? '0').toString()) ?? 0;
    final id = m['id']?.toString() ?? '';
    return RiwayatKuis(
      id: id,
      judul: judul,
      skor: skor,
      benar: benar,
      salah: salah,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
backgroundColor: pelajarHeaderFooter,
      
      appBar: AppBar(
        title: const Text('Riwayat Kuis'),
        backgroundColor: pelajarHeaderFooter,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      
      // 2. BUNGKUS BODY DENGAN CONTAINER GRADIENT
      body: Container(
        decoration: backgroundGradient, // Terapkan gradient di sini
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _isLoading
              // 3. UBAH WARNA LOADING & TEKS AGAR TERLIHAT
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _fetchRiwayat,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                )
              : _riwayatList.isEmpty
              ? const Center(child: Text('Anda belum mengerjakan kuis.', style: TextStyle(color: Colors.white70, fontSize: 16)))
              : ListView.builder(
                  padding: const EdgeInsets.all(0),
                  itemCount: _riwayatList.length,
                  itemBuilder: (context, index) =>
                      _buildRiwayatItem(context, _riwayatList[index]),
                ),
        ),
      ),
      
      // 4. GANTI WARNA CONTAINER FOOTER
      bottomNavigationBar: Container(
        color: pelajarHeaderFooter, // Warna ini mengisi celah
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BottomAppBar(
            color: pelajarHeaderFooter,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.home, color: Colors.white, size: 30),
                  onPressed: () {
                    Navigator.pop(context); // Kembali ke halaman utama
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper widget ini tidak perlu diubah, warnanya sudah kontras
  Widget _buildRiwayatItem(BuildContext context, RiwayatKuis riwayat) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailRiwayatScreen(riwayat: riwayat),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFf5b881), 
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          riwayat.judul,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
