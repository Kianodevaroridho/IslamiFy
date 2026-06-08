import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../viewmodel/shalat_view_model.dart';
import '../model/shalat_schedule_response.dart';

class ShalatPage extends StatefulWidget {
  final VoidCallback? onBack;
  const ShalatPage({super.key, this.onBack});

  @override
  State<ShalatPage> createState() => _ShalatPageState();
}

class _ShalatPageState extends State<ShalatPage> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<ShalatViewModel>();
      vm.fetchMonthlySchedule(
        cityId: vm.currentCityId,
        year: _now.year,
        month: _now.month,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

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

  Map<String, dynamic> _getPrayerStatus(ShalatDaySchedule schedule) {
    final List<Map<String, String>> prayers = [
      {'name': 'Tahajud', 'time': '02:45'},
      {'name': 'Imsak', 'time': schedule.imsak},
      {'name': 'Subuh', 'time': schedule.subuh},
      {'name': 'Dhuha', 'time': schedule.dhuha},
      {'name': 'Dzuhur', 'time': schedule.dzuhur},
      {'name': 'Ashar', 'time': schedule.ashar},
      {'name': 'Maghrib', 'time': schedule.maghrib},
      {'name': 'Isya', 'time': schedule.isya},
    ];

    String countdownName = 'Tahajud';
    String highlightName = 'Imsak';
    DateTime? nextTime;

    // 1. Absolute next for countdown
    for (int i = 0; i < prayers.length; i++) {
      final pTime = _parseTime(prayers[i]['time']!);
      if (pTime == null) continue;
      if (_now.isBefore(pTime)) {
        countdownName = prayers[i]['name']!;
        nextTime = pTime;
        break;
      }
      if (i == prayers.length - 1) {
        countdownName = 'Tahajud';
        nextTime = _parseTime('02:45')!.add(const Duration(days: 1));
      }
    }

    // 2. Highlight next (standard only)
    final standardPrayers = ['Imsak', 'Subuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];
    for (int i = 0; i < prayers.length; i++) {
      final p = prayers[i];
      if (!standardPrayers.contains(p['name'])) continue;
      final pTime = _parseTime(p['time']!);
      if (pTime == null) continue;
      if (_now.isBefore(pTime)) {
        highlightName = p['name']!;
        break;
      }
      if (i == prayers.length - 1) {
        highlightName = 'Imsak';
      }
    }

    String countdownStr = '';
    if (nextTime != null) {
      final diff = nextTime.difference(_now);
      final h = diff.inHours;
      final m = diff.inMinutes.remainder(60);
      final s = diff.inSeconds.remainder(60);
      countdownStr = '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }

    return {
      'next': countdownName,
      'highlight': highlightName,
      'nextTime': nextTime != null ? DateFormat('HH.mm').format(nextTime) : '',
      'countdown': countdownStr,
      'list': prayers,
    };
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShalatViewModel>();
    const Color forestBrown = Color(0xFF1A1208);
    const Color goldColor = Color(0xFFC9A96E);

    return Scaffold(
      backgroundColor: const Color(0xFF1E1A14),
      body: Stack(
        children: [
          _buildHeaderBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(vm),
                Expanded(
                  child: vm.isLoading
                      ? const Center(child: CircularProgressIndicator(color: Colors.white))
                      : _buildMainContent(vm, forestBrown, goldColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBackground() {
    const Color darkBrown = Color(0xFF1A1208);
    const Color midBrown = Color(0xFF2C1F10);
    const Color deepBrown = Color(0xFF161008);

    return Container(
      height: 320,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [darkBrown, midBrown, deepBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(60),
          bottomRight: Radius.circular(60),
        ),
      ),
      child: Opacity(
        opacity: 0.05,
        child: Image.network(
          'https://www.transparenttextures.com/patterns/islamic-art.png',
          repeat: ImageRepeat.repeat,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildTopBar(ShalatViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: widget.onBack,
          ),
          Column(
            children: [
              Text(
                vm.currentCityName.toUpperCase(),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                DateFormat('EEEE, d MMMM y', 'id_ID').format(_now),
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: () => _showCitySearch(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(ShalatViewModel vm, Color primary, Color gold) {
    final schedule = _getTodaySchedule(vm.schedules);
    if (schedule == null) return const SizedBox.shrink();

    final status = _getPrayerStatus(schedule);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 10),
          _buildGlassCard(status, gold),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: status['list'].map<Widget>((p) {
                final bool isActive = p['name'] == status['highlight'];
                return _buildPrayerCard(p['name']!, (p['time'] ?? '').replaceAll(':', '.'), isActive, primary, gold);
              }).toList(),
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Pembaruan otomatis sesuai wilayah anda',
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 10),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildGlassCard(Map<String, dynamic> status, Color gold) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Text(
                  'WAKTU SAAT INI',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('HH:mm:ss').format(_now),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer_outlined, color: gold, size: 18),
                      const SizedBox(width: 10),
                      Text(
                        '${status['next']} dalam ${status['countdown']}',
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
          ),
        ),
      ),
    );
  }

  Widget _buildPrayerCard(String name, String time, bool isActive, Color primary, Color gold) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2218),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
        border: isActive ? Border.all(color: gold.withValues(alpha: 0.4), width: 1.0) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isActive ? gold.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getPrayerIcon(name),
                size: 16,
                color: isActive ? gold : Colors.white38,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? gold : Colors.white70,
              ),
            ),
            const Spacer(),
            Text(
              time,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isActive ? gold : Colors.white70,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 8),
              Icon(Icons.notifications_active_rounded, color: gold, size: 14),
            ],
          ],
        ),
      ),
    );
  }

  IconData _getPrayerIcon(String name) {
    switch (name) {
      case 'Tahajud': return Icons.nights_stay_rounded;
      case 'Imsak': return Icons.timer_outlined;
      case 'Subuh': return Icons.wb_twilight_rounded;
      case 'Dhuha': return Icons.wb_sunny_outlined;
      case 'Dzuhur': return Icons.wb_sunny_rounded;
      case 'Ashar': return Icons.wb_cloudy_rounded;
      case 'Maghrib': return Icons.wb_twilight_outlined;
      case 'Isya': return Icons.dark_mode_rounded;
      default: return Icons.access_time_rounded;
    }
  }

  void _showCitySearch(BuildContext context) async {
    final viewModel = context.read<ShalatViewModel>();
    final result = await showSearch(
      context: context,
      delegate: CitySearchDelegate(viewModel),
    );
    if (result != null) {
      viewModel.updateCity(
        int.parse(result['id']),
        result['lokasi'],
      );
    }
  }
}

class CitySearchDelegate extends SearchDelegate<Map<String, dynamic>?> {
  final ShalatViewModel viewModel;
  CitySearchDelegate(this.viewModel);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults();

  Widget _buildSearchResults() {
    if (query.length < 3) {
      return const Center(child: Text('Ketik minimal 3 karakter'));
    }

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: viewModel.searchCity(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('Kota tidak ditemukan'));
        }

        final cities = snapshot.data!;
        return ListView.builder(
          itemCount: cities.length,
          itemBuilder: (context, i) {
            final city = cities[i];
            return ListTile(
              title: Text(city['lokasi']),
              onTap: () => close(context, city),
            );
          },
        );
      },
    );
  }
}
