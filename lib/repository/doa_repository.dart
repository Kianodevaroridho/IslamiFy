import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../model/doa_response.dart';
import '../data/local_doa.dart';

class DoaRepository {
  final http.Client _client;
  DoaRepository({http.Client? client}) : _client = client ?? http.Client();

  Uri get _primaryUri {
    const baseUrl = 'https://api.myquran.com/v2/doa/semua';
    if (kIsWeb) {
      final encoded = Uri.encodeComponent(baseUrl);
      return Uri.parse('https://api.allorigins.win/raw?url=$encoded');
    }
    return Uri.parse(baseUrl);
  }

  Uri get _fallbackUri {
    return Uri.parse('https://open-api.my.id/api/doa');
  }

  Future<DoaResponse> getAllDoa() async {
    // Try Primary API
    try {
      final res = await _client.get(_primaryUri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final decoded = json.decode(res.body);
        return DoaResponse.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('Primary API failed: $e');
    }

    // Try Fallback API
    try {
      final res = await _client.get(_fallbackUri).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 && res.body.isNotEmpty) {
        final decoded = json.decode(res.body);
        return DoaResponse.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('Fallback API failed: $e');
    }

    // LAST RESORT: Local Data (Guarantees data presence)
    return DoaResponse(
      data: LocalDoa.data.map((e) => DoaItem.fromJson(e)).toList(),
    );
  }
}
