import 'package:http/http.dart' as http;
import './question_model.dart';
import 'dart:convert';

class Materi {
  final String id;
  final String nama;
  final String? file;
  final String? subNama;
  final String? detailMateri;
  final String? createdAt;

  Materi({
    required this.id,
    required this.nama,
    this.file,
    this.subNama,
    this.detailMateri,
    this.createdAt,
  });

  factory Materi.fromJson(Map<String, dynamic> json) {
    return Materi(
      id: json['id'].toString(),
      nama: (json['nama'] ?? json['judul'] ?? '').toString(),
      file: json['file']?.toString(),
      subNama: json['subNama']?.toString(),
      detailMateri: json['detailMateri']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }
}

class LeaderboardEntry {
  final String name;
  final int score;

  LeaderboardEntry({required this.name, required this.score});
}

class RiwayatKuis {
  final String id;
  final String judul;
  final int skor;
  final int benar;
  final int salah;

  RiwayatKuis({
    required this.id,
    required this.judul,
    required this.skor,
    required this.benar,
    required this.salah,
  });
}

class KuisDetail {
  final String id;
  final String judul;
  final List<Question> questions;
  final int kkm;

  KuisDetail({
    required this.id,
    required this.judul,
    required this.questions,
    required this.kkm,
  });
}

class DbConnection {
  final String _baseUrl = 'http://145.79.13.180:4000';
  late final Uri _soalApiUrl;
  late final Uri _quizApiUrl;

  DbConnection() {
    _soalApiUrl = Uri.parse('$_baseUrl/soal');
    _quizApiUrl = Uri.parse('$_baseUrl/quiz');
  }

  /// Ambil detail kuis (mock). Mengembalikan KuisDetail berisi list Question.
  Future<KuisDetail> fetchKuisDetail(String kuisId) async {
    // Panggil endpoint yang mengembalikan soal untuk kuis: GET /soal/quiz/{quiz_id}
    final uri = Uri.parse('$_baseUrl/soal/quiz/$kuisId');
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Gagal memuat detail kuis (status ${resp.statusCode})');
    }

    final body = jsonDecode(resp.body);
    final data = body is Map ? body['data'] : null;
    if (data is! List) {
      // Kembalikan KuisDetail kosong jika format tak terduga
      return KuisDetail(id: kuisId, judul: 'Kuis', questions: [], kkm: 0);
    }

    final questions = <Question>[];
    for (final raw in data) {
      final m = Map<String, dynamic>.from(raw as Map);
      final String id = m['id']?.toString() ?? '';
      final String soal = (m['soal'] ?? '').toString();
      final String a = (m['pilihanA'] ?? '').toString();
      final String b = (m['pilihanB'] ?? '').toString();
      final String c = (m['pilihanC'] ?? '').toString();
      final String d = (m['pilihanD'] ?? '').toString();
      final String jawabanBenar = (m['jawabanBenar'] ?? '').toString();

      final options = <String, bool>{a: false, b: false, c: false, d: false};

      String correctText = '';
      switch (jawabanBenar.toUpperCase()) {
        case 'A':
          correctText = a;
          break;
        case 'B':
          correctText = b;
          break;
        case 'C':
          correctText = c;
          break;
        case 'D':
          correctText = d;
          break;
        default:
          correctText = '';
      }

      questions.add(
        Question(
          id: id,
          title: soal,
          options: options,
          correctAnswer: correctText,
          score: 1,
        ),
      );
    }

    final int maxScore = questions.fold<int>(0, (sum, q) => sum + q.score);
    final int kkm = (maxScore + 1) ~/ 2; // minimal pass = ceil(maxScore/2)

    return KuisDetail(
      id: kuisId,
      judul: 'Kuis',
      questions: questions,
      kkm: kkm,
    );
  }

  /// Submit hasil kuis (mock). Saat ini hanya menunggu dan dianggap sukses.
  Future<void> submitHasilKuis(
    String kuisId,
    int skor,
    int benar,
    int salah,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Di sini Anda bisa melakukan POST ke backend jika tersedia.
    print('submitHasilKuis: kuis=$kuisId skor=$skor benar=$benar salah=$salah');
  }

  Future<void> addQuestion(Question question) async {
    // ... (kode addQuestion Anda)
  }

  Future<List<Question>> fetchQuestion() async {
    // ... (kode fetchQuestion Anda)
    return [];
  }

  Future<List<Materi>> fetchDaftarMateri() async {
    // Fetch real materi list from backend
    try {
      final uri = Uri.parse('$_baseUrl/materi');
      final resp = await http.get(uri);
      if (resp.statusCode != 200) {
        throw Exception('Status code ${resp.statusCode}');
      }
      final jsonBody = jsonDecode(resp.body);
      final data = jsonBody is Map ? jsonBody['data'] : null;
      if (data is List) {
        return data
            .map<Materi>((e) => Materi.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return [];
    } catch (e) {
      // On error, rethrow so UI can show error; caller may also choose to return mock data
      rethrow;
    }
  }

  Future<List<LeaderboardEntry>> fetchLeaderboard() async {
    print("Mengambil data leaderboard PALSU (mock data)...");

    await Future.delayed(const Duration(seconds: 1));

    final List<LeaderboardEntry> dataPalsu = [
      LeaderboardEntry(score: 1998, name: 'Mei'),
      LeaderboardEntry(score: 1993, name: 'Mora'),
      LeaderboardEntry(score: 1989, name: 'Tolo'),
      LeaderboardEntry(score: 1984, name: 'Pito'),
      LeaderboardEntry(score: 1944, name: 'Pema'),
      LeaderboardEntry(score: 1312, name: 'Afwan'),
      LeaderboardEntry(score: 1205, name: 'Teto'),
      LeaderboardEntry(score: 709, name: 'Moonr'),
    ];

    return dataPalsu;
  }

  Future<List<RiwayatKuis>> fetchDaftarRiwayat() async {
    print("Mengambil data riwayat PALSU (mock data)...");

    await Future.delayed(const Duration(seconds: 1));

    final List<RiwayatKuis> dataPalsu = [
      RiwayatKuis(
        id: '1',
        judul: 'Sejarah Proklamasi',
        skor: 80,
        benar: 8,
        salah: 2,
      ),
      RiwayatKuis(
        id: '2',
        judul: 'Sistem Pencernaan Manusia',
        skor: 90,
        benar: 9,
        salah: 1,
      ),
      RiwayatKuis(id: '3', judul: 'Geometri', skor: 70, benar: 7, salah: 3),
      RiwayatKuis(
        id: '4',
        judul: 'Logika Matematika',
        skor: 100,
        benar: 10,
        salah: 0,
      ),
    ];

    return dataPalsu;
  }
}
