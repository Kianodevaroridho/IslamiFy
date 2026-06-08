import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../viewmodel/ramadhan_view_model.dart';

class ShalatLogPage extends StatelessWidget {
  const ShalatLogPage({super.key});

  static const Color darkBrown = Color(0xFF1A1208);
  static const Color midBrown = Color(0xFF2C1F10);
  static const Color gold = Color(0xFFC9A96E);
  static const Color bgColor = Color(0xFF1E1A14);
  static const Color cardColor = Color(0xFF2A2218);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(now);
    final dayName = DateFormat('EEEE', 'id_ID').format(now);
    final dateFormatted = DateFormat('d MMMM yyyy', 'id_ID').format(now);

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── STICKY HEADER ──
          _buildHeader(context, dayName, dateFormatted),

          Expanded(
            child: Consumer<RamadhanViewModel>(
              builder: (context, vm, _) {
                final log = vm.getTodayLog();
                final doneCount = log.completedCount;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── STATS ROW (SIMPLE & CLEAN) ──
                      _buildSimpleStats(vm),
                      const SizedBox(height: 24),

                      // ── PROGRESS BAR ──
                      _buildProgressBar(doneCount),
                      const SizedBox(height: 28),

                      // ── SECTION TITLE ──
                      Text(
                        'Checklist Shalat',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── SIMPLE & CLEAN PRAYER TILES ──
                      _buildSimpleTile(
                        context, vm, todayStr,
                        name: 'Subuh',
                        key: 'subuh',
                        done: log.subuh,
                        time: '04:30',
                      ),
                      _buildSimpleTile(
                        context, vm, todayStr,
                        name: 'Dzuhur',
                        key: 'dzuhur',
                        done: log.dzuhur,
                        time: '12:00',
                      ),
                      _buildSimpleTile(
                        context, vm, todayStr,
                        name: 'Ashar',
                        key: 'ashar',
                        done: log.ashar,
                        time: '15:15',
                      ),
                      _buildSimpleTile(
                        context, vm, todayStr,
                        name: 'Maghrib',
                        key: 'maghrib',
                        done: log.maghrib,
                        time: '18:00',
                      ),
                      _buildSimpleTile(
                        context, vm, todayStr,
                        name: 'Isya',
                        key: 'isya',
                        done: log.isya,
                        time: '19:15',
                      ),

                      const SizedBox(height: 24),

                      // ── CONGRATS BANNER (IF COMPLETE) ──
                      if (log.isComplete) _buildCongratsBanner(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String dayName, String dateFormatted) {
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Laporan Shalat',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dayName,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              dateFormatted,
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Icon(Icons.mosque_rounded, color: gold.withValues(alpha: 0.2), size: 48),
                      ],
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

  Widget _buildSimpleStats(RamadhanViewModel vm) {
    return Row(
      children: [
        _buildStatItem('${vm.totalShalatCompleted}', 'Total Shalat'),
        _buildVerticalDivider(),
        _buildStatItem('${vm.currentStreak} Hari', 'Streak Aktif'),
        _buildVerticalDivider(),
        _buildStatItem('${vm.perfectDays}', 'Hari 5/5'),
      ],
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      width: 1,
      height: 24,
      color: Colors.white.withValues(alpha: 0.1),
    );
  }

  Widget _buildProgressBar(int completedCount) {
    final progress = completedCount / 5;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progres Hari Ini',
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
              Text(
                '$completedCount dari 5',
                style: GoogleFonts.poppins(
                  color: gold,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: darkBrown.withValues(alpha: 0.5),
              valueColor: const AlwaysStoppedAnimation<Color>(gold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleTile(
    BuildContext context,
    RamadhanViewModel vm,
    String date, {
    required String name,
    required String key,
    required bool done,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => vm.toggleShalat(date, key, !done),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: done ? gold.withValues(alpha: 0.5) : gold.withValues(alpha: 0.1),
                width: done ? 1.2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon (Simple & Neat)
                Icon(
                  done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: done ? gold : Colors.white.withValues(alpha: 0.2),
                  size: 24,
                ),
                const SizedBox(width: 14),

                // Name & Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.poppins(
                          color: done ? gold : Colors.white,
                          fontWeight: done ? FontWeight.w600 : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Sekitar $time WIB',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                // Check text
                Text(
                  done ? 'Sudah' : 'Belum',
                  style: GoogleFonts.poppins(
                    color: done ? gold : Colors.white.withValues(alpha: 0.4),
                    fontWeight: done ? FontWeight.w600 : FontWeight.normal,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCongratsBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: gold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Alhamdulillah! Shalat hari ini telah lengkap.',
              style: GoogleFonts.poppins(
                color: gold,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
