import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/husna_response.dart';

class HusnaRepository {
  final http.Client _client;
  HusnaRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<HusnaResponse> getAllHusna() async {
    final url = Uri.parse('https://api.myquran.com/v2/husna/all');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('Gagal memuat Asmaul Husna');
    }

    final jsonMap = json.decode(res.body);
    return HusnaResponse.fromJson(jsonMap);
  }
}
