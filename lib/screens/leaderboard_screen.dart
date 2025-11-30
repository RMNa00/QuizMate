import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
// Hapus 'import db_connection.dart', kita tidak membutuhkannya di sini

// 1. Model data DIBUAT LOKAL di file ini
class LeaderboardEntry {
  final String name;
  final int score;
  LeaderboardEntry({required this.name, required this.score});
}

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Future<List<LeaderboardEntry>> _leaderboardFuture;
  // Hapus 'final DbConnection _db = DbConnection();'

  // Fetch leaderboard from backend
  final String _baseUrl = 'http://145.79.13.180:4000';

  Future<List<LeaderboardEntry>> _fetchLeaderboard() async {
    final uri = Uri.parse('$_baseUrl/hasil/leaderboard/today');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Failed to load leaderboard (status ${resp.statusCode})');
    }
    final j = jsonDecode(resp.body);
    final data = j is Map ? j['data'] : null;
    if (data is List) {
      return data.map<LeaderboardEntry>((e) {
        final name = e['name']?.toString() ?? '';
        final score = int.tryParse(e['total_skor']?.toString() ?? '') ?? 0;
        return LeaderboardEntry(name: name, score: score);
      }).toList();
    }
    return [];
  }

  @override
  void initState() {
    super.initState();
    // call backend
    _leaderboardFuture = _fetchLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: backgroundGradient,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: FutureBuilder<List<LeaderboardEntry>>(
                future: _leaderboardFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }
                  print(snapshot.hasError);

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'Leaderboard masih kosong.',
                        style: TextStyle(color: Colors.white),
                      ),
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

                  final leaderboard = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 16.0,
                    ),
                    itemCount: leaderboard.length,
                    itemBuilder: (context, index) {
                      return _buildRankItem(leaderboard[index]);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Header yang sudah menggunakan gambar Anda
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Image.asset(
        'assets/images/leaderboardbg.png',
        height: 150, // Sesuaikan ukuran ini agar proporsional
        errorBuilder: (context, error, stackTrace) {
          return const Text(
            'CONGRATULATION',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        },
      ),
    );
  }

  // Item ranking (tidak berubah)
  Widget _buildRankItem(LeaderboardEntry entry) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(30.0),
        ),
        child: Row(
          children: [
            const Icon(Icons.star, color: Colors.yellow, size: 24),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.score.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  entry.name,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
