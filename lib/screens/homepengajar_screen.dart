import 'package:flutter/material.dart';
import 'package:quizz_app/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quizz_app/screens/leaderboard_screen.dart';
import 'package:quizz_app/screens/profilepengajar_screen.dart';
import 'package:quizz_app/screens/materi_menu_screen.dart';
import 'package:quizz_app/screens/daftar_kontrol_soal_screen.dart';
import 'package:quizz_app/screens/input_soal_screen.dart';

class HomePengajarScreen extends StatefulWidget {
  const HomePengajarScreen({super.key});

  @override
  State<HomePengajarScreen> createState() => _HomePengajarScreenState();
}

class _HomePengajarScreenState extends State<HomePengajarScreen> {
  int _selectedIndex = 0;

  // use instance list so page widgets can initialize and read latest prefs
  final List<Widget> _pages = <Widget>[
    HomePengajarPageContent(),
    LeaderboardScreen(),
    ProfilePengajarScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1c2d57),
      body: _pages.elementAt(_selectedIndex),
      bottomNavigationBar: Container(
        color: const Color(0xFF1c2d57),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BottomNavigationBar(
            backgroundColor: const Color(0xFF1c2d57),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white.withOpacity(0.5),
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: 'Leaderboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePengajarPageContent extends StatefulWidget {
  const HomePengajarPageContent({super.key});

  @override
  State<HomePengajarPageContent> createState() =>
      _HomePengajarPageContentState();
}

class _HomePengajarPageContentState extends State<HomePengajarPageContent> {
  String _displayName = 'Pengajar';

  @override
  void initState() {
    super.initState();
    _loadDisplayName();
  }

  Future<void> _loadDisplayName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString('display_name');
      if (name != null && mounted) setState(() => _displayName = name);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGuru,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF1c2d57),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: SafeArea(bottom: false, child: _buildHeader()),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildMenuItem(
                    context: context,
                    iconPath: 'assets/images/buku.png',
                    title: 'Materi',
                    color: const Color(0xFFa491d9),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MateriMenuScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  _buildMenuItem(
                    context: context,
                    iconPath: 'assets/images/hpkuis.png',
                    title: 'Input Soal',
                    color: const Color(0xFFee91a3),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InputSoalScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  _buildMenuItem(
                    context: context,
                    iconPath: 'assets/images/noteriwayat.png',
                    title: 'Kontrol Soal',
                    color: const Color(0xFFf5b881),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DaftarKontrolSoalScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32.0, 10.0, 20.0, 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hai $_displayName!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _displayName,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
          Image.asset('assets/images/logoquizmate.png', height: 65),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required String title,
    required String iconPath,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        padding: const EdgeInsets.symmetric(horizontal: 30),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            SizedBox(width: 80, height: 80, child: Image.asset(iconPath)),
            const SizedBox(width: 18),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
