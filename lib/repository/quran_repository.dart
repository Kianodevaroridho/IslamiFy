import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/quran_response.dart';

class QuranRepository {
  final http.Client _client;
  QuranRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<QuranSurahResponse> getAllSurah() async {
    final url = Uri.parse('https://api.myquran.com/v2/quran/surat/semua');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('Gagal memuat daftar surah');
    }

    final jsonMap = json.decode(res.body);
    return QuranSurahResponse.fromJson(jsonMap);
  }

  Future<QuranAyatResponse> getAyat(int surahNumber, int start, int length) async {
    final url = Uri.parse('https://api.myquran.com/v2/quran/ayat/$surahNumber/$start/$length');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('Gagal memuat ayat: ${res.statusCode}');
    }

    final jsonMap = json.decode(res.body);
    final response = QuranAyatResponse.fromJson(jsonMap);

    if (!response.status) {
      throw Exception(response.message ?? 'Gagal memuat ayat dari API');
    }

    return response;
  }
}
