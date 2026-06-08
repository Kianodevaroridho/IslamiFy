import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutPage extends StatelessWidget {
  final VoidCallback? onBack;
  const AboutPage({super.key, this.onBack});

  static const Color darkBrown = Color(0xFF1A1208);
  static const Color midBrown = Color(0xFF2C1F10);
  static const Color gold = Color(0xFFC9A96E);
  static const Color bgColor = Color(0xFF1E1A14);
  static const Color cardColor = Color(0xFF2A2218);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // Header Simpel
          _buildHeader(context),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Logo & Nama Aplikasi
                  _buildAppIdentity(),
                  const SizedBox(height: 28),

                  // Deskripsi
                  _buildSectionTitle('Tentang Aplikasi'),
                  const SizedBox(height: 8),
                  _buildInfoCard(
                    child: Text(
                      "Islamify merupakan platform asisten ibadah digital yang dirancang untuk membantu umat Muslim menjalankan aktivitas ibadah sehari-hari dengan lebih mudah, teratur, dan bermakna. Aplikasi ini menyediakan fitur pengingat salat 5 waktu, pembacaan Al-Qur'an, kumpulan doa harian, penunjuk arah kiblat, tasbih digital, serta jurnal ibadah untuk memantau perkembangan amal dan aktivitas spiritual. Dengan antarmuka yang sederhana dan nyaman digunakan, Islamify hadir sebagai teman ibadah dan penuntun hati dalam mendekatkan diri kepada Allah SWT, kapan saja dan di mana saja.",
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Fitur Unggulan
                  _buildSectionTitle('Fitur Unggulan'),
                  const SizedBox(height: 8),
                  _buildInfoCard(
                    child: Column(
                      children: [
                        _buildFeatureRow(Icons.mosque_rounded, 'Jadwal Shalat', 'Pemantau jadwal waktu shalat 5 waktu.'),
                        _buildDivider(),
                        _buildFeatureRow(Icons.menu_book_rounded, 'Al-Qur\'an Digital', 'Membaca ayat suci beserta terjemahannya.'),
                        _buildDivider(),
                        _buildFeatureRow(Icons.explore_rounded, 'Arah Kiblat', 'Kompas penunjuk kiblat sesuai lokasi Anda.'),
                        _buildDivider(),
                        _buildFeatureRow(Icons.pan_tool_rounded, 'Doa & Tasbih', 'Kumpulan doa harian & penghitung tasbih digital.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // API & Sumber Data
                  _buildSectionTitle('Sumber Data & API'),
                  const SizedBox(height: 8),
                  _buildInfoCard(
                    child: Column(
                      children: [
                        _buildSourceRow(Icons.api_rounded, 'API Jadwal Shalat', 'Kementerian Agama RI (Kemenag)'),
                        _buildDivider(),
                        _buildSourceRow(Icons.menu_book_rounded, 'API Al-Quran', 'Equran ID & API Terbuka'),
                        _buildDivider(),
                        _buildSourceRow(Icons.save_rounded, 'Penyimpanan Lokal', 'SharedPreferences (Offline Cache)'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Doa Penutup
                  Text(
                    '"Sebaik-baik manusia adalah yang paling bermanfaat bagi orang lain."\n(HR. Thabrani)',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: gold,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Footer Copyright
                  Text(
                    '© 2026 Islamify. All Rights Reserved.',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkBrown, midBrown, Color(0xFF161008)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Image.network(
                'https://www.transparenttextures.com/patterns/islamic-art.png',
                repeat: ImageRepeat.repeat,
                color: Colors.white,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Row(
                children: [
                  if (onBack != null)
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                      onPressed: onBack,
                    ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            'Tentang Aplikasi',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Info & Pengembang',
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppIdentity() {
    return Column(
      children: [
        Image.asset(
          'assets/Islamify.png',
          width: 80,
          height: 80,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
             return const Icon(Icons.mosque_rounded, color: gold, size: 80);
          },
        ),
        const SizedBox(height: 16),
        Text(
          'ISLAMIFY',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: gold.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Versi 1.0.0 (Stabil)',
            style: GoogleFonts.poppins(
              color: gold,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildProfileRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: gold, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 12,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildSourceRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: gold, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureRow(IconData icon, String label, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: gold, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        height: 1,
        color: Colors.white.withValues(alpha: 0.05),
      ),
    );
  }
}
