import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HaditsHarianPage extends StatelessWidget {
  final VoidCallback? onBack;
  const HaditsHarianPage({super.key, this.onBack});

  static const Color darkBrown = Color(0xFF1A1208);
  static const Color midBrown = Color(0xFF2C1F10);
  static const Color gold = Color(0xFFC9A96E);
  static const Color bgColor = Color(0xFF1E1A14);

  @override
  Widget build(BuildContext context) {
    // Data hadits sederhana
    final List<Map<String, String>> haditsList = [
      {
        'tema': 'Niat',
        'arab': 'إِنَّمَا الْأَعْمَالُ بِالنِّيَّاتِ',
        'arti': 'Sesungguhnya amal itu tergantung pada niatnya.',
        'perawi': 'HR. Bukhari dan Muslim',
      },
      {
        'tema': 'Senyum itu Sedekah',
        'arab': 'تَبَسُّمُكَ فِى وَجْهِ أَخِيكَ لَكَ صَدَقَةٌ',
        'arti': 'Senyummu di hadapan saudaramu adalah sedekah bagimu.',
        'perawi': 'HR. Tirmidzi',
      },
      {
        'tema': 'Menahan Marah',
        'arab': 'لَيْسَ الشَّدِيدُ بِالصُّرَعَةِ، إِنَّمَا الشَّدِيدُ الَّذِى يَمْلِكُ نَفْسَهُ عِنْدَ الْغَضَبِ',
        'arti': 'Orang hebat bukanlah orang yang selalu menang bertarung. Orang hebat adalah orang yang bisa mengendalikan dirinya ketika marah.',
        'perawi': 'HR. Bukhari dan Muslim',
      },
      {
        'tema': 'Kebersihan',
        'arab': 'الطُّهُورُ شَطْرُ الإِيمَانِ',
        'arti': 'Bersuci (kebersihan) itu adalah sebagian dari iman.',
        'perawi': 'HR. Muslim',
      },
      {
        'tema': 'Menuntut Ilmu',
        'arab': 'طَلَبُ الْعِلْمِ فَرِيضَةٌ عَلَى كُلِّ مُسْلِمٍ',
        'arti': 'Menuntut ilmu itu wajib atas setiap muslim.',
        'perawi': 'HR. Ibnu Majah',
      },
      {
        'tema': 'Berkata Baik atau Diam',
        'arab': 'مَنْ كَانَ يُؤْمِنُ بِاللَّهِ وَالْيَوْمِ الآخِرِ فَلْيَقُلْ خَيْرًا أَوْ لِيَصْمُتْ',
        'arti': 'Barangsiapa beriman kepada Allah dan hari akhir, hendaklah ia berkata baik atau diam.',
        'perawi': 'HR. Bukhari dan Muslim',
      },
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: haditsList.length,
              itemBuilder: (context, index) {
                final item = haditsList[index];
                return _buildHaditsCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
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
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: onBack,
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            'Hadits Harian',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Kumpulan hadits pilihan',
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

  Widget _buildHaditsCard(Map<String, String> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2218),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: gold.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item['tema']!,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              item['arab']!,
              textAlign: TextAlign.right,
              style: GoogleFonts.amiri(
                color: gold,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.8,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item['arti']!,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.bookmark_rounded, color: gold, size: 14),
              const SizedBox(width: 8),
              Text(
                item['perawi']!,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
