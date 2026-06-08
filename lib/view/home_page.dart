import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'menu_view.dart';
import 'doa_page.dart';
import 'quran_surah_page.dart';
import 'shalat_page.dart';
import 'qibla_page.dart';
import 'husna_page.dart';
import 'tasbih_page.dart';
import 'catatan_ramadhan_page.dart';
import 'about_page.dart';
import 'hadits_harian_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      MenuView(onMenuSelect: (index) {
        setState(() => _currentIndex = index); 
      }),
      ShalatPage(onBack: () => setState(() => _currentIndex = 0)),
      DoaPage(onBack: () => setState(() => _currentIndex = 0)),
      QuranSurahPage(onBack: () => setState(() => _currentIndex = 0)),
      QiblaPage(onBack: () => setState(() => _currentIndex = 0)),
      HusnaPage(onBack: () => setState(() => _currentIndex = 0)),
      TasbihPage(onBack: () => setState(() => _currentIndex = 0)),
      CatatanRamadhanPage(onBack: () => setState(() => _currentIndex = 0)),
      AboutPage(onBack: () => setState(() => _currentIndex = 0)),
      HaditsHarianPage(onBack: () => setState(() => _currentIndex = 0)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    const Color darkBrown = Color(0xFF1A1208);
    const Color gold = Color(0xFFC9A96E);

    // Map the internal _currentIndex to the BottomNavigationBar index
    int getNavbarIndex() {
      if (_currentIndex == 0) return 0; // Beranda
      if (_currentIndex == 1) return 1; // Shalat
      if (_currentIndex == 3) return 2; // Quran
      if (_currentIndex == 2) return 3; // Doa
      if (_currentIndex == 8) return 4; // Tentang
      return 0; // Default to Beranda for other pages
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: darkBrown,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          child: BottomNavigationBar(
            currentIndex: getNavbarIndex(),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedFontSize: 11,
            unselectedFontSize: 10,
            selectedItemColor: gold,
            unselectedItemColor: Colors.white.withValues(alpha: 0.35),
            selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            unselectedLabelStyle: GoogleFonts.poppins(),
            onTap: (index) {
              setState(() {
                if (index == 0) _currentIndex = 0;
                if (index == 1) _currentIndex = 1;
                if (index == 2) _currentIndex = 3;
                if (index == 3) _currentIndex = 2;
                if (index == 4) _currentIndex = 8;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined, size: 24),
                activeIcon: Icon(Icons.home_rounded, size: 28),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.access_time_outlined, size: 24),
                activeIcon: Icon(Icons.access_time_filled_rounded, size: 28),
                label: 'Shalat',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_book_outlined, size: 24),
                activeIcon: Icon(Icons.menu_book, size: 28),
                label: 'Quran',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border_rounded, size: 24),
                activeIcon: Icon(Icons.favorite_rounded, size: 28),
                label: 'Doa',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded, size: 24),
                activeIcon: Icon(Icons.person_rounded, size: 28),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1A14),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFC9A96E).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, size: 64, color: Color(0xFFC9A96E)),
            ),
            const SizedBox(height: 24),
            Text(
              'Fitur Segera Datang',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Kami sedang menyiapkan sesuatu yang luar biasa untuk Anda.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
