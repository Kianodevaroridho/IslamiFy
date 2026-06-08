import 'package:flutter/foundation.dart';

import '../model/shalat_schedule_response.dart';
import '../repository/shalat_repository.dart';

class ShalatViewModel extends ChangeNotifier {
  final ShalatRepository _repo;
  ShalatViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<ShalatDaySchedule> _schedules = [];

  int _currentCityId = 1301; // Default: CIANJUR
  String _currentCityName = 'KOTA CIANJUR';
  DateTime _currentDate = DateTime.now();

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ShalatDaySchedule> get schedules => _schedules;

  int get currentCityId => _currentCityId;
  String get currentCityName => _currentCityName;
  DateTime get currentDate => _currentDate;

  Future<void> updateCity(int id, String name) async {
    _currentCityId = id;
    _currentCityName = name;
    await fetchMonthlySchedule(
      cityId: _currentCityId,
      year: _currentDate.year,
      month: _currentDate.month,
    );
  }

  Future<void> nextMonth() async {
    _currentDate = DateTime(_currentDate.year, _currentDate.month + 1);
    await fetchMonthlySchedule(
      cityId: _currentCityId,
      year: _currentDate.year,
      month: _currentDate.month,
    );
  }

  Future<void> prevMonth() async {
    _currentDate = DateTime(_currentDate.year, _currentDate.month - 1);
    await fetchMonthlySchedule(
      cityId: _currentCityId,
      year: _currentDate.year,
      month: _currentDate.month,
    );
  }

  Future<List<Map<String, dynamic>>> searchCity(String query) async {
    return _repo.searchCity(query);
  }

  Future<void> fetchMonthlySchedule({
    required int cityId,
    required int year,
    required int month,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getMonthlySchedule(
        cityId: cityId,
        year: year,
        month: month,
      );
      _schedules = res.schedules;
    } catch (e) {
      _error = e.toString();
      _schedules = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}