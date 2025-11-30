import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quizz_app/screens/hasil_quiz_screen.dart';
import 'package:quizz_app/models/question_model.dart';

class QuizSoalScreen extends StatefulWidget {
  final String kuisId;
  final String kuisJudul;

  const QuizSoalScreen({
    super.key,
    required this.kuisId,
    required this.kuisJudul,
  });

  @override
  _QuizSoalScreenState createState() => _QuizSoalScreenState();
}

class _QuizSoalScreenState extends State<QuizSoalScreen> {
  final String _baseUrl = 'http://145.79.13.180:4000';

  List<Question> _questions = [];
  int _kkm = 0;
  int _currentIndex = 0;
  final Map<String, String> _selectedAnswers = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadKuis();
  }

  Future<void> _loadKuis() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final uri = Uri.parse('$_baseUrl/soal/quiz/${widget.kuisId}');
      final resp = await http.get(uri);
      if (resp.statusCode != 200) {
        throw Exception('Status ${resp.statusCode}');
      }

      final body = jsonDecode(resp.body);
      final data = body is Map ? body['data'] : null;
      if (data is! List) {
        setState(() => _questions = []);
      } else {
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

          final options = <String, bool>{
            a: false,
            b: false,
            c: false,
            d: false,
          };

          String correctText = '';
          switch (jawabanBenar.toUpperCase()) {
            case 'A': correctText = a; break;
            case 'B': correctText = b; break;
            case 'C': correctText = c; break;
            case 'D': correctText = d; break;
            default: correctText = '';
          }
          
          if (options.containsKey(correctText)) {
            options[correctText] = true;
          } else {
            // Handle jika jawabanBenar (misal 'A') tidak cocok dengan teks pilihanA
            if (options.keys.isNotEmpty) {
              correctText = options.keys.first; // Fallback
              options[correctText] = true;
            }
          }

          questions.add(
            Question(
              id: id,
              title: soal,
              options: options,
              correctAnswer: correctText,
              score: 1, // Anda bisa atur skor dari API jika ada
            ),
          );
        }

        final int maxScore = questions.fold<int>(0, (sum, q) => sum + q.score);
        final int kkm = (maxScore + 1) ~/ 2;

        setState(() {
          _questions = questions;
          _kkm = kkm;
        });
      }
    } catch (e) {
      setState(() {
        _questions = [];
      });
      print('Gagal memuat soal: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitHasilKuisLocal(
    String kuisId,
    int skor,
    int benar,
    int salah,
  ) async {
    // ... (FungSI API SUBMIT ANDA - TIDAK DIUBAH)
    final prefs = await SharedPreferences.getInstance();
    final String userId = prefs.getString('user_id') ?? '1';

    for (final question in _questions) {
      final userAnswer = _selectedAnswers[question.id] ?? '';
      final bool isCorrect = userAnswer == question.correctAnswer;
      final int soalScore = isCorrect ? question.score : 0;

      final Map<String, dynamic> payload = {
        'quizzId': kuisId.toString(),
        'userId': userId.toString(),
        'score': soalScore.toString(),
        'soalId': question.id.toString(),
        'jawaban': isCorrect ? 'benar' : 'salah',
      };

      try {
        final uri = Uri.parse('$_baseUrl/hasil/add');
        final resp = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        );

        if (resp.statusCode != 200 && resp.statusCode != 201) {
          print('Gagal mengirim hasil untuk soal ${question.id}: status ${resp.statusCode}');
        } else {
          print('Berhasil mengirim hasil untuk soal ${question.id}');
        }
      } catch (e) {
        print('Error saat POST hasil untuk soal ${question.id}: $e');
      }
    }
  }

  void _selectAnswer(String questionId, String answer) {
    setState(() {
      _selectedAnswers[questionId] = answer;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  void _prevQuestion() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  // --- 1. POP-UP KONFIRMASI "SELESAI" (BENTUK DIALOG) ---
  void _showSubmitDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Apakah anda yakin untuk mengumpulkan dan mengecek semua soal dengan benar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Tutup dialog
              _submitQuiz(); // Lanjutkan submit
            },
            child: const Text('Ya, Yakin'),
          ),
        ],
      ),
    );
  }

  // --- 2. POP-UP PERINGATAN "BELUM DIJAWAB" (BENTUK SNACKBAR DARI BAWAH) ---
  void _showWarningSnackBar() {
    ScaffoldMessenger.of(context).removeCurrentSnackBar(); // Hapus jika ada
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Anda harus memilih jawaban terlebih dahulu!'),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating, // Muncul di atas (floating)
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _submitQuiz() async {
    int totalScore = 0;
    int totalBenar = 0;
    int totalSalah = 0;

    for (var question in _questions) {
      if (_selectedAnswers[question.id] == question.correctAnswer) {
        totalScore += question.score;
        totalBenar++;
      } else {
        totalSalah++;
      }
    }

    await _submitHasilKuisLocal(widget.kuisId, totalScore, totalBenar, totalSalah);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => HasilKuisScreen(
            questions: _questions,
            selectedAnswers: _selectedAnswers,
            totalScore: totalScore,
            kkm: _kkm,
            benar: totalBenar,
            salah: totalSalah,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- 3. REVISI HEADER (GAP HILANG) ---
      // Atur warna Scaffold agar sama dengan AppBar
      backgroundColor: pelajarHeaderFooter, 
      appBar: AppBar(
        title: Text(widget.kuisJudul),
        backgroundColor: pelajarHeaderFooter,
        foregroundColor: Colors.white,
        // Hapus 'shape' agar header rata dan tidak ada 'gap'
      ),
      // --- BATAS REVISI HEADER ---

      body: Container(
        decoration: backgroundGradient,
        width: double.infinity,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          if (_questions.isNotEmpty) ...[
                            Text(
                              'Soal ${_currentIndex + 1} dari ${_questions.length}',
                              style: const TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _questions[_currentIndex].title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 30),
                            ..._buildOptions(_questions[_currentIndex]),
                          ] else ...[
                            const Center(
                              child: Text(
                                'Tidak ada soal untuk kuis ini.',
                                style: TextStyle(color: Colors.white, fontSize: 18),
                              ),
                            )
                          ]
                        ],
                      ),
                    ),

                    // --- 4. REVISI LOGIKA TOMBOL NAVIGASI ---
                    if (_questions.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                            label: const Text('Kembali', style: TextStyle(color: Colors.white)),
                            onPressed: _currentIndex == 0 ? null : _prevQuestion,
                          ),
                          
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: (_currentIndex == _questions.length - 1) ? Colors.green : Colors.blue,
                            ),
                            onPressed: () {
                              // Cek dulu apakah soal SAAT INI sudah dijawab
                              final String currentQuestionId = _questions[_currentIndex].id;
                              final bool isAnswered = _selectedAnswers.containsKey(currentQuestionId);

                              // Cek apakah ini soal terakhir
                              if (_currentIndex == _questions.length - 1) {
                                // --- INI SOAL TERAKHIR (TOMBOL SELESAI) ---
                                if (isAnswered) {
                                  // Jika sudah dijawab, tampilkan konfirmasi submit
                                  _showSubmitDialog();
                                } else {
                                  // Jika belum dijawab, tampilkan peringatan
                                  _showWarningSnackBar();
                                }
                              } else {
                                // --- INI BUKAN SOAL TERAKHIR (TOMBOL BERIKUTNYA) ---
                                if (isAnswered) {
                                  // Jika sudah dijawab, lanjut
                                  _nextQuestion();
                                } else {
                                  // Jika belum dijawab, tampilkan peringatan
                                  _showWarningSnackBar();
                                }
                              }
                            },
                            child: Text(
                              (_currentIndex == _questions.length - 1) ? 'Selesai' : 'Berikutnya',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  List<Widget> _buildOptions(Question question) {
    return question.options.keys.map((optionText) {
      final isSelected = _selectedAnswers[question.id] == optionText;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: GestureDetector(
          onTap: () => _selectAnswer(question.id, optionText),
          child: Container(
            padding: const EdgeInsets.all(16.0),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: isSelected ? Border.all(color: Colors.blue, width: 3) : null,
            ),
            child: Text(
              optionText,
              style: TextStyle(
                color: isSelected ? Colors.blue : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }).toList();
  }
}