
import 'package:flutter/material.dart';
import './home_screen.dart'; // Halaman untuk Pelajar
import './homepengajar_screen.dart'; // Halaman untuk Pengajar
import '../constants.dart';
import './register_screen.dart';
import './forgot_password_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

enum UserRole { pengajar, pelajar }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  UserRole _selectedRole = UserRole.pelajar;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // REVISI FUNGSI LOGIN: kirim POST ke backend dan simpan token
  Future<void> _login() async {
    final String role = _selectedRole == UserRole.pengajar
        ? 'Pengajar'
        : 'Pelajar';
    final String username = _usernameController.text.trim();
    final String password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      _showSnackBar('Username dan password harus diisi');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse('http://145.79.13.180:4000/auth/login');
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': username,
          'password': password,
          'role': role.toLowerCase(),
        }),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        try {
          final prefs = await SharedPreferences.getInstance();

          // ✅ Ambil accessToken
          final String? token = body is Map ? body['accessToken'] : null;
          if (token != null) {
            await prefs.setString('auth_token', token);
          } else {
            _showSnackBar('Token tidak ditemukan dalam respons.');
            return;
          }

          // ✅ Ambil data pengguna
          final data = body['data'];
          if (data is! Map) {
            _showSnackBar('Data pengguna tidak valid.');
            return;
          }

          // Simpan user_id
          final dynamic userId = data['userId'];
          if (userId != null) {
            await prefs.setString('user_id', userId.toString());
          }

          // Simpan display_name
          final String displayName =
              data['name'] ?? _usernameController.text.trim();
          await prefs.setString('display_name', displayName);

          // Simpan role (opsional, untuk debug atau logika tambahan)
          final String? userRole = data['role'];
          if (userRole != null) {
            await prefs.setString('user_role', userRole);
          }

          // Debug log (bisa dihapus nanti)
          print('Login sukses:');
          print('- user_id: $userId');
          print('- display_name: $displayName');
          print('- role: $userRole');

          // Navigasi berdasarkan role
          if (userRole == 'pengajar') {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const HomePengajarScreen(),
              ),
            );
          } else if (userRole == 'pelajar') {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else {
            _showSnackBar('Role tidak dikenali: $userRole');
          }
        } catch (e) {
          _showSnackBar('Gagal menyimpan data login: $e');
        }
      } else {
        String message = 'Login gagal Username atau password salah.';
        try {
          final body = jsonDecode(response.body);
          if (body is Map && body['message'] != null) message = body['message'];
        } catch (_) {}
        _showSnackBar(message);
      }
    } catch (e) {
      _showSnackBar('Terjadi kesalahan jaringan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } else {
      print(message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: backgroundGradient,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/logoquizmate.png', height: 130),
                  const SizedBox(height: 40),
                  Text(
                    _selectedRole == UserRole.pengajar
                        ? 'Selamat Datang, Pengajar!'
                        : 'Hai, Pelajar! Siap untuk belajar hal baru?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 40),
                  _buildTextField(
                    controller: _usernameController,
                    hintText: 'Username',
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _passwordController,
                    hintText: 'Password',
                    isPassword: true,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(
                          255,
                          216,
                          210,
                          210,
                        ),
                        foregroundColor: const Color(0xFF2A2A72),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF2A2A72),
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  _buildRoleSelector(),
                  const SizedBox(height: 20),
                  _buildRegisterLink(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ... sisa kode dan helper widget tidak ada perubahan
  Widget _buildRoleSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => setState(() => _selectedRole = UserRole.pengajar),
          child: Text(
            'Pengajar',
            style: TextStyle(
              color: _selectedRole == UserRole.pengajar
                  ? Colors.white
                  : Colors.white54,
              fontSize: 16,
              fontWeight: _selectedRole == UserRole.pengajar
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text('|', style: TextStyle(color: Colors.white54, fontSize: 16)),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => setState(() => _selectedRole = UserRole.pelajar),
          child: Text(
            'Pelajar',
            style: TextStyle(
              color: _selectedRole == UserRole.pelajar
                  ? Colors.white
                  : Colors.white54,
              fontSize: 16,
              fontWeight: _selectedRole == UserRole.pelajar
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 24,
        ),
      ),
    );
  }

  Widget _buildRegisterLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Belum punya akun?',
          style: TextStyle(color: Colors.white70),
        ),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RegisterScreen()),
            );
          },
          child: const Text(
            'Buat akun',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
