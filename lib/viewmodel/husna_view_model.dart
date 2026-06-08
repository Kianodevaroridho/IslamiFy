import 'package:flutter/foundation.dart';
import '../model/husna_response.dart';
import '../repository/husna_repository.dart';

class HusnaViewModel extends ChangeNotifier {
  final HusnaRepository _repo;
  HusnaViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<HusnaItem> _husnaList = [];
  List<HusnaItem> _filteredHusna = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<HusnaItem> get husnaList => _filteredHusna;

  bool isSelectionMode = false;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  void setCurrentIndex(int index) {
    if (_husnaList.isEmpty) return;
    if (index >= 0 && index < _husnaList.length) {
      _currentIndex = index;
      notifyListeners();
    }
  }

  void nextIndex() {
    if (_husnaList.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _husnaList.length;
    notifyListeners();
  }

  Future<void> fetchAllHusna() async {
    if (_husnaList.isNotEmpty) return; // cache

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getAllHusna();
      _husnaList = res.data;
      _filteredHusna = _husnaList;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterHusna(String query) {
    if (query.isEmpty) {
      _filteredHusna = _husnaList;
    } else {
      _filteredHusna = _husnaList
          .where((item) =>
              item.latin.toLowerCase().contains(query.toLowerCase()) ||
              item.indo.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }
}
