import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/quran_response.dart';
import '../repository/quran_repository.dart';

class QuranViewModel extends ChangeNotifier {
  final QuranRepository _repo;
  final AudioPlayer _player = AudioPlayer();

  QuranViewModel(this._repo) {
    loadLastRead();
  }

  bool _isLoading = false;
  String? _error;
  List<QuranSurah> _surahList = [];
  List<QuranSurah> _filteredSurahList = [];
  List<QuranAyat> _ayatList = [];
  
  String? _currentlyPlayingSurah;
  bool _isPlaying = false;

  // Last Read State
  String? _lastReadSurahName;
  String? _lastReadSurahNumber;
  String? _lastReadAyat;
  String? _lastReadJuz;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<QuranSurah> get surahList => _filteredSurahList.isEmpty && _surahList.isNotEmpty && _query.isEmpty 
      ? _surahList : _filteredSurahList;
  List<QuranAyat> get ayatList => _ayatList;
  
  String? get currentlyPlayingSurah => _currentlyPlayingSurah;
  bool get isPlaying => _isPlaying;
  
  String? get lastReadSurahName => _lastReadSurahName;
  String? get lastReadSurahNumber => _lastReadSurahNumber;
  String? get lastReadAyat => _lastReadAyat;
  String? get lastReadJuz => _lastReadJuz;
  String _query = '';

  void searchSurah(String query) {
    _query = query;
    if (query.isEmpty) {
      _filteredSurahList = _surahList;
    } else {
      _filteredSurahList = _surahList
          .where((s) => s.nameId.toLowerCase().contains(query.toLowerCase()) || 
                      s.number.contains(query))
          .toList();
    }
    notifyListeners();
  }

  Future<void> fetchAllSurah() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getAllSurah();
      _surahList = res.data;
      _filteredSurahList = _surahList;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAyat(int surahNumber, int totalAyat) async {
    _isLoading = true;
    _error = null;
    _ayatList = [];
    notifyListeners();

    try {
      int start = 1;
      const int limit = 30;

      while (start <= totalAyat) {
        int currentLimit = limit;
        if (start + currentLimit - 1 > totalAyat) {
          currentLimit = totalAyat - start + 1;
        }

        final res = await _repo.getAyat(surahNumber, start, currentLimit);
        _ayatList.addAll(res.data);
        
        notifyListeners();
        start += limit;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> playAudio(String surahNumber, String url) async {
    try {
      if (_currentlyPlayingSurah == surahNumber && _isPlaying) {
        await _player.pause();
        _isPlaying = false;
      } else if (_currentlyPlayingSurah == surahNumber && !_isPlaying) {
        await _player.play();
        _isPlaying = true;
      } else {
        await _player.stop();
        _currentlyPlayingSurah = surahNumber;
        await _player.setUrl(url);
        _player.play();
        _isPlaying = true;
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Audio Playback Error: $e");
    }
  }

  Future<void> stopAudio() async {
    await _player.stop();
    _isPlaying = false;
    _currentlyPlayingSurah = null;
    notifyListeners();
  }

  // Persistence Logic
  Future<void> saveLastRead(String name, String number, String ayat, String juz) async {
    _lastReadSurahName = name;
    _lastReadSurahNumber = number;
    _lastReadAyat = ayat;
    _lastReadJuz = juz;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastReadSurahName', name);
    await prefs.setString('lastReadSurahNumber', number);
    await prefs.setString('lastReadAyat', ayat);
    await prefs.setString('lastReadJuz', juz);
  }

  Future<void> loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    _lastReadSurahName = prefs.getString('lastReadSurahName');
    _lastReadSurahNumber = prefs.getString('lastReadSurahNumber');
    _lastReadAyat = prefs.getString('lastReadAyat');
    _lastReadJuz = prefs.getString('lastReadJuz');
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
