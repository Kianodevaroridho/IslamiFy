import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import '../viewmodel/shalat_view_model.dart';
import '../viewmodel/husna_view_model.dart';
import '../model/shalat_schedule_response.dart';
import '../model/husna_response.dart';

class MenuView extends StatefulWidget {
  final Function(int) onMenuSelect;
  const MenuView({super.key, required this.onMenuSelect});

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  late Timer _timer;
  late DateTime _now;
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null);
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_dataLoaded) {
      _dataLoaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final shalatVm = context.read<ShalatViewModel>();
          shalatVm.fetchMonthlySchedule(
            cityId: shalatVm.currentCityId,
            year: _now.year,
            month: _now.month,
          );

          final husnaVm = context.read<HusnaViewModel>();
          husnaVm.fetchAllHusna();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // ── Helper methods ──

  ShalatDaySchedule? _getTodaySchedule(List<ShalatDaySchedule> schedules) {
    final todayStr = DateFormat('yyyy-MM-dd').format(_now);
    final todayDay = _now.day.toString().padLeft(2, '0');

    for (final s in schedules) {
      if (s.tanggal.contains(todayStr) ||
          s.tanggal.contains('/$todayDay/') ||
          s.tanggal.endsWith('-$todayDay')) {
        return s;
      }
    }
    return schedules.isNotEmpty
        ? schedules[(_now.day - 1).clamp(0, schedules.length - 1)]
        : null;
  }

  DateTime? _parseTime(String timeStr) {
    try {
      final cleaned = timeStr.replaceAll('.', ':').trim();
      final parts = cleaned.split(':');
      if (parts.length >= 2) {
        return DateTime(_now.year, _now.month, _now.day,
            int.parse(parts[0]), int.parse(parts[1]));
      }
    } catch (_) {}
    return null;
  }

  Map<String, dynamic> _getPrayerInfo(ShalatDaySchedule schedule) {
    final List<Map<String, String>> allPrayers = [
      {'name': 'Tahajud', 'time': '02:45'},
      {'name': 'Imsak', 'time': schedule.imsak},
      {'name': 'Subuh', 'time': schedule.subuh},
      {'name': 'Dhuha', 'time': schedule.dhuha},
      {'name': 'Dzuhur', 'time': schedule.dzuhur},
      {'name': 'Ashar', 'time': schedule.ashar},
      {'name': 'Maghrib', 'time': schedule.maghrib},
      {'name': 'Isya', 'time': schedule.isya},
    ];

    final displayPrayers = [
      {'name': 'Imsak', 'time': schedule.imsak},
      {'name': 'Subuh', 'time': schedule.subuh},
      {'name': 'Dzuhur', 'time': schedule.dzuhur},
      {'name': 'Ashar', 'time': schedule.ashar},
      {'name': 'Maghrib', 'time': schedule.maghrib},
      {'name': 'Isya', 'time': schedule.isya},
    ];

    String countdownName = 'Tahajud';
    String highlightName = 'Imsak';
    Duration countdown = Duration.zero;

    // 1. Calculate absolute next for countdown
    for (int i = 0; i < allPrayers.length; i++) {
      final pTime = _parseTime(allPrayers[i]['time']!);
      if (pTime == null) continue;
      if (_now.isBefore(pTime)) {
        countdownName = allPrayers[i]['name']!;
        countdown = pTime.difference(_now);
        break;
      }
      if (i == allPrayers.length - 1) {
        countdownName = 'Tahajud';
        final tomorrow = _parseTime('02:45')?.add(const Duration(days: 1));
        if (tomorrow != null) countdown = tomorrow.difference(_now);
      }
    }

    // 2. Calculate next for highlight (must be in displayPrayers)
    for (int i = 0; i < displayPrayers.length; i++) {
      final pTime = _parseTime(displayPrayers[i]['time']!);
      if (pTime == null) continue;
      if (_now.isBefore(pTime)) {
        highlightName = displayPrayers[i]['name']!;
        break;
      }
      if (i == displayPrayers.length - 1) {
        highlightName = 'Imsak';
      }
    }

    return {
      'nextPrayer': countdownName,
      'highlightName': highlightName,
      'countdown': countdown,
      'prayers': displayPrayers,
    };
  }

  String _formatCountdown(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${h.toString()}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  IconData _getPrayerIcon(String name) {
    switch (name) {
      case 'Imsak':
        return Icons.timer_outlined;
      case 'Subuh':
        return Icons.wb_twilight_rounded;
      case 'Dzuhur':
        return Icons.wb_sunny_rounded;
      case 'Ashar':
        return Icons.wb_cloudy_rounded;
      case 'Maghrib':
        return Icons.wb_twilight_outlined;
      case 'Isya':
        return Icons.dark_mode_rounded;
      default:
        return Icons.access_time;
    }
  }

  // ── Color constants (Brown Theme) ──
  static const Color darkBrown = Color(0xFF1A1208);
  static const Color midBrown = Color(0xFF2C1F10);
  static const Color gold = Color(0xFFC9A96E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [darkBrown, midBrown, Color(0xFF161008)],
          ),
        ),
        child: SafeArea(
          child: Consumer<ShalatViewModel>(
            builder: (context, vm, child) {
              final schedule = vm.schedules.isNotEmpty
                  ? _getTodaySchedule(vm.schedules)
                  : null;

              return Column(
                children: [
                  // ── HEADER ──
                  _buildHeader(schedule),

                  // ── MENU ──
                  Expanded(child: _buildMenuGrid()),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ShalatDaySchedule? schedule) {
    final dateStr = DateFormat('EEEE, d MMMM y', 'id_ID').format(_now);
    final timeStr = DateFormat('HH:mm').format(_now);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Title row ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ISLAMIFY',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: gold, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      timeStr,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            dateStr,
            style: GoogleFonts.poppins(
              color: gold.withValues(alpha: 0.8),
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 20),

          // ── Countdown Card ──
          if (schedule != null) _buildCountdownCard(schedule),
          if (schedule == null) _buildLoadingCard(),

          const SizedBox(height: 16),

          // ── Prayer Times Row ──
          if (schedule != null) _buildPrayerTimesRow(schedule),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20, height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2, color: Colors.white70,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Memuat jadwal shalat...',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownCard(ShalatDaySchedule schedule) {
    final info = _getPrayerInfo(schedule);
    final next = info['nextPrayer'] as String;
    final countdown = info['countdown'] as Duration;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.08),
            gold.withValues(alpha: 0.06),
          ],
        ),
        border: Border.all(color: gold.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  next,
                  style: GoogleFonts.poppins(
                    color: gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatCountdown(countdown),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gold.withValues(alpha: 0.15),
            ),
            child: Icon(
              _getPrayerIcon(next),
              color: gold,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesRow(ShalatDaySchedule schedule) {
    final info = _getPrayerInfo(schedule);
    final prayers = info['prayers'] as List<Map<String, String>>;
    final highlight = info['highlightName'] as String;

    return Row(
      children: prayers.map((p) {
        final isActive = p['name'] == highlight;
        return Expanded(
          child: Column(
            children: [
              Text(
                p['name']!,
                style: GoogleFonts.poppins(
                  color: isActive ? gold : Colors.white38,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? gold.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                  border: isActive ? Border.all(color: gold.withValues(alpha: 0.4)) : null,
                ),
                child: Icon(
                  _getPrayerIcon(p['name']!),
                  color: isActive ? gold : Colors.white30,
                  size: 14,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                (p['time'] ?? '').replaceAll(':', '.'),
                style: GoogleFonts.poppins(
                  color: isActive ? Colors.white : Colors.white54,
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMenuGrid() {
    final menus = [
      {'title': 'Arah Kiblat', 'icon': Icons.explore_outlined, 'index': 4},
      {'title': 'Asmaul Husna', 'icon': Icons.auto_awesome_outlined, 'index': 5},
      {'title': 'Tasbih Digital', 'icon': Icons.fingerprint, 'index': 6},
      {'title': 'Hadits Harian', 'icon': Icons.library_books_outlined, 'index': 9},
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1A14),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Fitur Pilihan',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // Catatan Ramadhan Card
            _buildRamadhanCard(() => widget.onMenuSelect(7)),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: menus.length,
              itemBuilder: (context, i) {
                return _buildMenuCard(
                  title: menus[i]['title'] as String,
                  icon: menus[i]['icon'] as IconData,
                  onTap: () {
                    final index = menus[i]['index'] as int;
                    if (index == 5) {
                      context.read<HusnaViewModel>().isSelectionMode = false;
                    }
                    widget.onMenuSelect(index);
                  },
                );
              },
            ),
            const SizedBox(height: 10),
            Consumer<HusnaViewModel>(
              builder: (context, husnaVm, _) {
                if (husnaVm.isLoading || husnaVm.husnaList.isEmpty) {
                  return const SizedBox.shrink();
                }
                
                final item = husnaVm.husnaList[husnaVm.currentIndex];
                
                return _buildAsmaulHusnaCard(
                  item, 
                  () {
                    husnaVm.isSelectionMode = true;
                    widget.onMenuSelect(5);
                  }
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildAsmaulHusnaCard(HusnaItem item, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1A14), 
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: gold.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_rounded, color: gold.withValues(alpha: 0.8), size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Asmaul Husna',
                    style: GoogleFonts.poppins(
                      color: gold.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  item.arab,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.amiri(
                    color: gold,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    height: 1.8,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '"${item.indo}"',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    item.latin,
                    style: GoogleFonts.poppins(
                      color: gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRamadhanCard(VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [darkBrown, midBrown],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: gold.withValues(alpha: 0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bulan Suci',
                      style: GoogleFonts.poppins(
                        color: gold.withValues(alpha: 0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Catatan Ramadhan',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Pantau ibadah puasa dan tarawih Anda',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: gold,
                  size: 32,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2A2218),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: gold.withValues(alpha: 0.08)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: gold, size: 18),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w500,
                  fontSize: 9,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
