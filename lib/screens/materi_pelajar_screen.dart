import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/models/db_connection.dart'; // keep Materi model here
import 'package:quizz_app/screens/detail_materi_screen.dart';

class MateriPelajarScreen extends StatefulWidget {
  const MateriPelajarScreen({super.key});

  @override
  State<MateriPelajarScreen> createState() => _MateriPelajarScreenState();
}

class _MateriPelajarScreenState extends State<MateriPelajarScreen> {
  bool _isLoading = true;
  String? _error;
  List<Materi> _materiList = [];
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
        throw Exception('Status ${resp.statusCode}');
      }
      final j = jsonDecode(resp.body);
      final data = j is Map ? j['data'] : null;
      if (data is List) {
        _materiList = data
            .map<Materi>((e) => Materi.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        _materiList = [];
      }
    } catch (e) {
      _error = 'Gagal memuat materi: $e';
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pelajarContent,
      appBar: AppBar(
        title: const Text('Daftar Materi'),
        backgroundColor: pelajarHeaderFooter,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _fetchMateri,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              )
            : _materiList.isEmpty
            ? const Center(child: Text('Belum ada materi.'))
            : ListView.builder(
                padding: const EdgeInsets.all(0),
                itemCount: _materiList.length,
                itemBuilder: (context, index) =>
                    _buildMateriItem(context, _materiList[index]),
              ),
      ),
      bottomNavigationBar: Container(
        color: pelajarContent,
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
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMateriItem(BuildContext context, Materi materi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: ElevatedButton(
        onPressed: () async {
          // Navigasi ke halaman detail materi
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailMateriScreen(materi: materi),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFea9d9f),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          materi.nama,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
