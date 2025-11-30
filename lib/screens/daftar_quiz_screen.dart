import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/screens/quizsoal_screen.dart'; // Halaman untuk mengerjakan kuis
import 'package:quizz_app/models/db_connection.dart'; // Import DbConnection
import 'dart:async'; // Untuk data palsu
import 'package:http/http.dart' as http;
import 'dart:convert';

// 1. KITA BUAT MODEL DATA LOKAL DI FILE INI
// Model ini mewakili "Judul Kuis" yang diambil dari inputan pengajar
class KuisInfo {
  final String id;
  final String judul;
  // Anda bisa tambahkan info lain, misal: 'jumlahSoal'

  KuisInfo({required this.id, required this.judul});
}

// 2. WIDGET UTAMA (STATEFUL)
class DaftarKuisScreen extends StatefulWidget {
  const DaftarKuisScreen({super.key});

  @override
  State<DaftarKuisScreen> createState() => _DaftarKuisScreenState();
}

class _DaftarKuisScreenState extends State<DaftarKuisScreen> {
  late Future<List<KuisInfo>> _kuisFuture;

  // 3. Ambil daftar kuis dari backend (`GET /quizz`).
  // Jika backend tidak tersedia, fungsi akan melempar error yang ditangani oleh UI.
  final String _baseUrl = 'http://145.79.13.180:4000';

  Future<List<KuisInfo>> _fetchDaftarKuis() async {
    final uri = Uri.parse('$_baseUrl/quizz');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Gagal memuat daftar kuis (status ${resp.statusCode})');
    }

    final body = jsonDecode(resp.body);
    final data = body is Map ? body['data'] : null;
    if (data is! List) return [];

    return data.map<KuisInfo>((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return KuisInfo(
        id: m['id']?.toString() ?? '',
        judul: (m['nama'] ?? m['judul'] ?? '').toString(),
      );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    // Panggil fungsi yang mengambil daftar kuis dari backend
    _kuisFuture = _fetchDaftarKuis();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 4. MENGGUNAKAN BACKGROUND GRADIENT
      body: Container(
        decoration: backgroundGradient,
        child: Column(
          children: [
            _buildCurvedHeader(context), // Header kustom
            // 5. KONTEN DAFTAR KUIS
            Expanded(
              child: FutureBuilder<List<KuisInfo>>(
                future: _kuisFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada kuis yang tersedia.',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  // Jika data berhasil dimuat
                  final kuisList = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.all(24.0),
                    itemCount: kuisList.length,
                    itemBuilder: (context, index) {
                      return _buildKuisItem(context, kuisList[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // 6. FOOTER KUSTOM DENGAN TOMBOL HOME
      bottomNavigationBar: Container(
        color: pelajarContent, // Warna untuk mengisi celah lengkungan
        child: ClipRRect(
          child: BottomAppBar(
            color: pelajarHeaderFooter, // Warna ungu tua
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

  // Helper widget untuk Header
  Widget _buildCurvedHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: pelajarHeaderFooter,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 20.0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const Expanded(
                child: Text(
                  'Pilih Kuis',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 40), // Placeholder
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget untuk membuat tombol kuis
  Widget _buildKuisItem(BuildContext context, KuisInfo kuis) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: ElevatedButton(
        onPressed: () {
          // 7. NAVIGASI KE HALAMAN KUIS SEBENARNYA
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => QuizSoalScreen(
                kuisId: kuis.id,
                kuisJudul: kuis.judul, // Kirim judulnya
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFdb5a8f),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          kuis.judul,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
