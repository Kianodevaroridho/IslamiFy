import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodel/quran_view_model.dart';
import 'quran_ayat_page.dart';

class QuranSurahPage extends StatefulWidget {
  final VoidCallback? onBack;
  const QuranSurahPage({super.key, this.onBack});

  @override
  State<QuranSurahPage> createState() => _QuranSurahPageState();
}

class _QuranSurahPageState extends State<QuranSurahPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuranViewModel>().fetchAllSurah();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF1A1208);
    const Color goldColor = Color(0xFFC9A96E);
    const Color bgColor = Color(0xFF1E1A14);
    final vm = context.watch<QuranViewModel>();

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── STICKY HEADER ──
          _buildStickyHeader(primaryColor, vm),

          // ── LIST CONTENT ──
          Expanded(
            child: vm.isLoading && vm.surahList.isEmpty
                ? const Center(child: CircularProgressIndicator(color: primaryColor))
                : _buildContent(vm, primaryColor, goldColor),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader(Color primary, QuranViewModel vm) {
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
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        onPressed: widget.onBack,
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Al-Quran',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => vm.searchSurah(val),
                      decoration: InputDecoration(
                        hintText: 'Cari Surah (Contoh: Al-Kahf...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF1A1208), size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(QuranViewModel vm, Color primary, Color gold) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      physics: const BouncingScrollPhysics(),
      itemCount: vm.surahList.length,
      itemBuilder: (context, index) {
        final surah = vm.surahList[index];
        return _buildSurahItem(surah, vm, primary, gold);
      },
    );
  }

  Widget _buildSurahItem(dynamic surah, QuranViewModel vm, Color primary, Color gold) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2218),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primary, Color(0xFF2C1F10)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              surah.number,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ),
        ),
        title: Text(
          surah.nameId,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
        subtitle: Text(
          '${surah.translationId} • ${surah.numberOfVerses} Ayat',
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.white,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              surah.nameShort,
              style: GoogleFonts.amiri(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: gold,
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
          ],
        ),
        onTap: () {
          vm.saveLastRead(surah.nameId, surah.number, "1", "1");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QuranAyatPage(
                surahNumber: int.parse(surah.number),
                surahName: surah.nameId,
                maxAyat: int.parse(surah.numberOfVerses),
              ),
            ),
          );
        },
      ),
    );
  }
}
