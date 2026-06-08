import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/ramadhan_models.dart';
import '../repository/ramadhan_repository.dart';

class RamadhanViewModel extends ChangeNotifier {
  final RamadhanRepository _repository;

  RamadhanViewModel(this._repository) {
    loadAllData();
  }

  // ── State ──
  List<ShalatLog> _shalatLogs = [];
  List<CeramahLog> _ceramahLogs = [];
  List<InfaqLog> _infaqLogs = [];
  bool _isLoading = false;

  List<ShalatLog> get shalatLogs => _shalatLogs;
  List<CeramahLog> get ceramahLogs => _ceramahLogs;
  List<InfaqLog> get infaqLogs => _infaqLogs;
  bool get isLoading => _isLoading;

  // ── Computed Properties ──

  int get totalShalatCompleted {
    int total = 0;
    for (final log in _shalatLogs) {
      total += log.completedCount;
    }
    return total;
  }

  int get totalShalatDays => _shalatLogs.length;

  int get perfectDays => _shalatLogs.where((l) => l.isComplete).length;

  int get currentStreak {
    int streak = 0;
    final sorted = List<ShalatLog>.from(_shalatLogs)
      ..sort((a, b) => b.date.compareTo(a.date));
    for (final log in sorted) {
      if (log.isComplete) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  double get totalInfaq {
    double total = 0;
    for (final log in _infaqLogs) {
      total += log.jumlah;
    }
    return total;
  }

  int get totalCeramah => _ceramahLogs.length;

  // ── Load All Data ──

  Future<void> loadAllData() async {
    _isLoading = true;
    notifyListeners();

    _shalatLogs = await _repository.getShalatLogs();
    _ceramahLogs = await _repository.getCeramahLogs();
    _infaqLogs = await _repository.getInfaqLogs();

    _isLoading = false;
    notifyListeners();
  }

  // ── Shalat Operations ──

  ShalatLog getTodayLog() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final existing = _shalatLogs.where((l) => l.date == today);
    if (existing.isNotEmpty) return existing.first;
    return ShalatLog(date: today);
  }

  ShalatLog getLogForDate(String date) {
    final existing = _shalatLogs.where((l) => l.date == date);
    if (existing.isNotEmpty) return existing.first;
    return ShalatLog(date: date);
  }

  Future<void> toggleShalat(String date, String prayer, bool value) async {
    final log = getLogForDate(date);
    switch (prayer) {
      case 'subuh':
        log.subuh = value;
        break;
      case 'dzuhur':
        log.dzuhur = value;
        break;
      case 'ashar':
        log.ashar = value;
        break;
      case 'maghrib':
        log.maghrib = value;
        break;
      case 'isya':
        log.isya = value;
        break;
    }

    final index = _shalatLogs.indexWhere((e) => e.date == date);
    if (index != -1) {
      _shalatLogs[index] = log;
    } else {
      _shalatLogs.insert(0, log);
    }

    await _repository.updateShalatLog(log);
    notifyListeners();
  }

  // ── Ceramah Operations ──

  Future<void> addCeramah(CeramahLog log) async {
    _ceramahLogs.insert(0, log);
    await _repository.addCeramahLog(log);
    notifyListeners();
  }

  Future<void> deleteCeramah(String id) async {
    _ceramahLogs.removeWhere((e) => e.id == id);
    await _repository.deleteCeramahLog(id);
    notifyListeners();
  }

  // ── Infaq Operations ──

  Future<void> addInfaq(InfaqLog log) async {
    _infaqLogs.insert(0, log);
    await _repository.addInfaqLog(log);
    notifyListeners();
  }

  Future<void> deleteInfaq(String id) async {
    _infaqLogs.removeWhere((e) => e.id == id);
    await _repository.deleteInfaqLog(id);
    notifyListeners();
  }
}
