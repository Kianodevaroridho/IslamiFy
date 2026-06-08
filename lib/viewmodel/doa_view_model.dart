import 'package:flutter/foundation.dart';
import '../model/doa_response.dart';
import '../repository/doa_repository.dart';

class DoaViewModel extends ChangeNotifier {
  final DoaRepository _repo;
  DoaViewModel(this._repo);

  bool _isLoading = false;
  String? _error;
  List<DoaItem> _doaList = [];
  List<DoaItem> _filteredDoa = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<DoaItem> get doaList => _filteredDoa;

  Future<void> fetchAllDoa() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getAllDoa();
      _doaList = res.data;
      _filteredDoa = _doaList;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterDoa(String query) {
    if (query.isEmpty) {
      _filteredDoa = _doaList;
    } else {
      _filteredDoa = _doaList
          .where((item) => item.judul.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }
}
