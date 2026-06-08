import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodel/quran_view_model.dart';
import '../model/quran_response.dart';

class QuranAyatPage extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final int maxAyat;

  const QuranAyatPage({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.maxAyat,
  });

  @override
  State<QuranAyatPage> createState() => _QuranAyatPageState();
}

class _QuranAyatPageState extends State<QuranAyatPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<QuranViewModel>();
      vm.fetchAyat(widget.surahNumber, widget.maxAyat);
      
      final juz = _getJuzForSurah(widget.surahNumber);
      vm.saveLastRead(widget.surahName, widget.surahNumber.toString(), "1", juz.toString());
    });
  }

  int _getJuzForSurah(int num) {
    if (num <= 1) return 1;
    if (num <= 3) return 2;
    if (num <= 5) return 3;
    return (num / 4).ceil(); 
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QuranViewModel>();
    final isNotFatihah = widget.surahNumber != 1;
    final isNotTawbah = widget.surahNumber != 9;
    const Color primaryColor = Color(0xFF1A1208);
    const Color goldColor = Color(0xFFC9A96E);
    const Color bgColor = Color(0xFF1E1A14);

    QuranSurah? currentSurah;
    try {
      currentSurah = vm.surahList.firstWhere((s) => int.parse(s.number) == widget.surahNumber);
    } catch (_) {}

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── STICKY HEADER ──
          _buildStickyHeader(primaryColor, currentSurah),

          // ── LIST CONTENT ──
          Expanded(
            child: vm.isLoading && vm.ayatList.isEmpty
                ? const Center(child: CircularProgressIndicator(color: primaryColor))
                : _buildAyatList(vm, isNotFatihah, isNotTawbah, primaryColor, goldColor),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader(Color primary, QuranSurah? surah) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1208), Color(0xFF2C1F10), Color(0xFF161008)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            widget.surahName,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            surah?.translationId ?? 'Memuat...',
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline, color: Colors.white, size: 22),
                    onPressed: () {
                      if (surah != null) _showTafsirDialog(context, surah);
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

  Widget _buildAyatList(QuranViewModel vm, bool isNotFatihah, bool isNotTawbah, Color primary, Color gold) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      physics: const BouncingScrollPhysics(),
      itemCount: vm.ayatList.length + (isNotFatihah && isNotTawbah ? 1 : 0),
      itemBuilder: (context, index) {
        if (isNotFatihah && isNotTawbah && index == 0) {
          return _buildBismillah(primary, gold);
        }

        final realIndex = isNotFatihah && isNotTawbah ? index - 1 : index;
        final ayat = vm.ayatList[realIndex];

        return Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2218),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ayat Header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            ayat.ayah, 
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.share_outlined, size: 18, color: Colors.grey),
                      const SizedBox(width: 16),
                      const Icon(Icons.bookmark_border_rounded, size: 18, color: Colors.grey),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Arabic
                Text(
                  ayat.arab,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.amiri(
                    fontSize: 30,
                    height: 2.0,
                    fontWeight: FontWeight.bold,
                    color: gold,
                  ),
                ),
                const SizedBox(height: 24),
                // Latin
                Text(
                  ayat.latin,
                  style: GoogleFonts.poppins(
                    fontStyle: FontStyle.italic,
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                // Translation
                Text(
                  ayat.text,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showTafsirDialog(BuildContext context, QuranSurah surah) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tafsir Surah ${surah.nameId}',
                        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        surah.tafsir,
                        style: GoogleFonts.poppins(fontSize: 14, height: 1.6, color: Colors.grey[800]),
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBismillah(Color primary, Color gold) {
    return Container(
      margin: const EdgeInsets.only(bottom: 32, top: 10),
      child: Center(
        child: Text(
          'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
          style: GoogleFonts.amiri(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: gold,
          ),
        ),
      ),
    );
  }
}
