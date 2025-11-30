import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/models/question_model.dart';

class HasilKuisScreen extends StatelessWidget {
  final List<Question> questions;
  final Map<String, String> selectedAnswers;
  final int totalScore;
  final int kkm;
  final int benar;
  final int salah;

  const HasilKuisScreen({
    super.key,
    required this.questions,
    required this.selectedAnswers,
    required this.totalScore,
    required this.kkm,
    required this.benar,
    required this.salah,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLulus = totalScore >= kkm;

    return Scaffold(
      backgroundColor: pelajarHeaderFooter,
      appBar: AppBar(
        title: const Text('Hasil Kuis'),
        backgroundColor: pelajarHeaderFooter,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false, // Sembunyikan tombol back
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: Container(
        decoration: backgroundGradient,
        width: double.infinity,
        child: Column(
          children: [
            // --- BAGIAN SKOR ---
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Text(
                    isLulus
                        ? 'Selamat, Anda Lulus!'
                        : 'Tetap Semangat, Coba Lagi!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isLulus ? Colors.greenAccent : Colors.yellowAccent,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Skor Anda: $totalScore',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Skor Minimal (KKM): $kkm',
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        'Benar: $benar',
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        'Salah: $salah',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // --- BAGIAN REVIEW JAWABAN ---
            const Text(
              'Review Jawaban',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(color: Colors.white54, indent: 24, endIndent: 24),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final question = questions[index];
                  final userAnswer = selectedAnswers[question.id];
                  final isCorrect = userAnswer == question.correctAnswer;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Soal ${index + 1}: ${question.title}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Jawaban Anda: ${userAnswer ?? "(Tidak dijawab)"}',
                          style: TextStyle(
                            color: isCorrect
                                ? Colors.greenAccent
                                : Colors.redAccent,
                          ),
                        ),
                        if (!isCorrect)
                          Text(
                            'Jawaban Benar: ${question.correctAnswer}',
                            style: const TextStyle(color: Colors.greenAccent),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Tombol Kembali ke Home
            Padding(
              padding: const EdgeInsets.all(22.0),
              child: ElevatedButton(
                onPressed: () {
                  // Kembali ke halaman utama (home_screen)
                  // Hapus halaman daftar kuis & halaman kuis dari tumpukan
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text('Kembali ke Home'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
