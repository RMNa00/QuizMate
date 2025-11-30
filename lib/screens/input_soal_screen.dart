import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class InputSoalScreen extends StatefulWidget {
  const InputSoalScreen({super.key});

  @override
  State<InputSoalScreen> createState() => _InputSoalScreenState();
}

class _InputSoalScreenState extends State<InputSoalScreen> {
  final _judulKuisController = TextEditingController();
  final _soalController = TextEditingController();
  final List<TextEditingController> _opsiControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  int? _jawabanBenarIndex;
  bool _isSubmitting = false;
  final List<Map<String, String>> _pendingSoal = [];
  String? _createdQuizzId;

  @override
  void dispose() {
    _judulKuisController.dispose();
    _soalController.dispose();
    for (var controller in _opsiControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _simpanSoal() async {
    final soal = _soalController.text.trim();
    final opsi = _opsiControllers.map((c) => c.text.trim()).toList();

    if (soal.isEmpty ||
        opsi.any((o) => o.isEmpty) ||
        _jawabanBenarIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi semua field dan pilih jawaban benar'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final jawabanMap = ['A', 'B', 'C', 'D'];
    if (_createdQuizzId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buat kuis dengan tombol Kirim Semua terlebih dahulu'),
        ),
      );
      setState(() => _isSubmitting = false);
      return;
    }

    final payload = {
      'pertanyaan': soal,
      'pertanyaanA': opsi[0],
      'pertanyaanB': opsi[1],
      'pertanyaanC': opsi[2],
      'pertanyaanD': opsi[3],
      'jawabanBenar': jawabanMap[_jawabanBenarIndex!],
      'pembahasan': "pembahasan",
      'quizzId': _createdQuizzId!,
    };

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final uri = Uri.parse('http://145.79.13.180:4000/soal/add');
      final headers = {'Content-Type': 'application/json'};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Soal berhasil disimpan')));
        Navigator.pop(context);
      } else {
        String message = 'Gagal menyimpan soal (status ${response.statusCode})';
        try {
          final body = jsonDecode(response.body);
          if (body is Map && body['details'] != null) message = body['details'];
        } catch (_) {}
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _tambahSoalLagi() {
    final soal = _soalController.text.trim();
    final opsi = _opsiControllers.map((c) => c.text.trim()).toList();

    if (soal.isEmpty ||
        opsi.any((o) => o.isEmpty) ||
        _jawabanBenarIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lengkapi semua field dan pilih jawaban benar sebelum menambah',
          ),
        ),
      );
      return;
    }

    final jawabanMap = ['A', 'B', 'C', 'D'];
    final item = {
      'pertanyaan': soal,
      'pertanyaanA': opsi[0],
      'pertanyaanB': opsi[1],
      'pertanyaanC': opsi[2],
      'pertanyaanD': opsi[3],
      'jawabanBenar': jawabanMap[_jawabanBenarIndex!],
      'pembahasan': "wokee",
    };

    setState(() {
      _pendingSoal.add(item);
      _soalController.clear();
      for (var controller in _opsiControllers) {
        controller.clear();
      }
      _jawabanBenarIndex = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Soal ditambahkan (total pending: ${_pendingSoal.length})',
        ),
      ),
    );
  }

  Future<void> _kirimSemua() async {
    if (_pendingSoal.isEmpty) return;

    final namaKuis = _judulKuisController.text.trim();
    if (namaKuis.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi nama kuis terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    int success = 0;
    int fail = 0;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final userId = prefs.getString('user_id');

      // 1) create quizz first
      final quizzUri = Uri.parse('http://145.79.13.180:4000/quizz/add');
      final headers = {'Content-Type': 'application/json'};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final quizzBody = {
        'nama': namaKuis,
        'deskripsi': 'okesip',
        'type': "pretest",
        'userId': userId,
      };
      print('Membuat kuis dengan data: $quizzBody');
      final quizzResp = await http.post(
        quizzUri,
        headers: headers,
        body: jsonEncode(quizzBody),
      );
      if (!(quizzResp.statusCode == 200 || quizzResp.statusCode == 201)) {
        String message = 'Gagal membuat kuis (status ${quizzResp.statusCode})';
        try {
          final b = jsonDecode(quizzResp.body);
          if (b is Map && b['message'] != null) message = b['message'];
        } catch (_) {}
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        return;
      }

      final quizzJson = jsonDecode(quizzResp.body);
      final quizzId = quizzJson is Map
          ? (quizzJson['data']?['id']?.toString() ??
                quizzJson['id']?.toString())
          : null;
      if (quizzId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membaca id kuis dari respons')),
        );
        return;
      }
      _createdQuizzId = quizzId;

      // 2) send each pending soal with quizzId
      final soalUri = Uri.parse('http://145.79.13.180:4000/soal/add');
      final items = List<Map<String, String>>.from(_pendingSoal);
      for (final item in items) {
        print('Mengirim soal: $item');
        final toSend = Map<String, dynamic>.from(item);
        toSend['quizzId'] = _createdQuizzId;
        try {
          final resp = await http.post(
            soalUri,
            headers: headers,
            body: jsonEncode(toSend),
          );
          if (resp.statusCode == 200 || resp.statusCode == 201) {
            success++;
            setState(() => _pendingSoal.remove(item));
          } else {
            fail++;
          }
        } catch (_) {
          fail++;
        }
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kirim selesai: $success berhasil, $fail gagal')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGuru,
      appBar: AppBar(
        title: const Text('Input Soal'),
        backgroundColor: const Color(0xFF6A3F89),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),

            TextField(
              controller: _judulKuisController,
              decoration: InputDecoration(
                hintText: 'Masukkan Judul Kuis/Soal...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16.0),
              ),
            ),
            const SizedBox(height: 30),

            TextField(
              controller: _soalController,
              decoration: InputDecoration(
                hintText: 'Masukkan soal ...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.all(16.0),
              ),
            ),
            const SizedBox(height: 30),

            ...List.generate(4, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _opsiControllers[index],
                        decoration: InputDecoration(
                          hintText: 'Pilihan ${index + 1}',
                          filled: true,
                          fillColor: const Color(0xFFEAD0E0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15.0),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16.0,
                            horizontal: 20.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Checkbox(
                      value: _jawabanBenarIndex == index,
                      onChanged: (bool? newValue) {
                        setState(() {
                          if (newValue == true) {
                            _jawabanBenarIndex = index;
                          } else {
                            if (_jawabanBenarIndex == index) {
                              _jawabanBenarIndex = null;
                            }
                          }
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 30),

            // Pending soal list (added via +)
            if (_pendingSoal.isNotEmpty) ...[
              Text(
                'Pending soal: ${_pendingSoal.length}',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _pendingSoal.length,
                  itemBuilder: (context, idx) {
                    final p = _pendingSoal[idx];
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        p['pertanyaan'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.white70),
                        onPressed: () {
                          setState(() => _pendingSoal.removeAt(idx));
                        },
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // ElevatedButton(
                //   onPressed: _isSubmitting ? null : _simpanSoal,
                //   style: ElevatedButton.styleFrom(
                //     backgroundColor: Colors.green,
                //     padding: const EdgeInsets.symmetric(
                //       vertical: 16,
                //       horizontal: 50,
                //     ),
                //     shape: RoundedRectangleBorder(
                //       borderRadius: BorderRadius.circular(30),
                //     ),
                //   ),
                //   child: _isSubmitting
                //       ? const SizedBox(
                //           height: 18,
                //           width: 18,
                //           child: CircularProgressIndicator(
                //             color: Colors.white,
                //             strokeWidth: 2,
                //           ),
                //         )
                //       : const Text(
                //           'OK',
                //           style: TextStyle(
                //             fontSize: 18,
                //             fontWeight: FontWeight.bold,
                //             color: Colors.white,
                //           ),
                //         ),
                // ),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _tambahSoalLagi,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 50,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_pendingSoal.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _kirimSemua,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A7F62),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Kirim Semua',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
