import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'package:quizz_app/models/db_connection.dart'; // Import untuk class RiwayatKuis

class DetailRiwayatScreen extends StatelessWidget {
  // Terima data riwayat yang dikirim dari halaman daftar
  final RiwayatKuis riwayat;

  const DetailRiwayatScreen({super.key, required this.riwayat});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pelajarContent, // Background ungu muda
      appBar: AppBar(
        title: Text(riwayat.judul), // Judul kuis di AppBar
        backgroundColor: pelajarHeaderFooter,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Icon "Selamat"
            const Icon(
              Icons.check_circle_outline,
              color: pelajarHeaderFooter,
              size: 100,
            ),
            const SizedBox(height: 20),
            const Text(
              'Skor Anda',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: pelajarHeaderFooter,
              ),
            ),
            const SizedBox(height: 10),

            // Tampilan SKOR BESAR
            Text(
              riwayat.skor.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: pelajarHeaderFooter,
              ),
            ),
            const SizedBox(height: 30),

            // Box detail Benar/Salah
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Kolom Benar
                  Column(
                    children: [
                      const Text(
                        'Benar',
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        riwayat.benar.toString(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  // Kolom Salah
                  Column(
                    children: [
                      const Text(
                        'Salah',
                        style: TextStyle(fontSize: 18, color: Colors.black54),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        riwayat.salah.toString(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Tombol Kembali
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Kembali ke daftar riwayat
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: pelajarHeaderFooter,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Kembali',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
