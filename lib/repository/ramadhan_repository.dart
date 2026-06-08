import 'package:shared_preferences/shared_preferences.dart';
import '../model/ramadhan_models.dart';

class RamadhanRepository {
  static const String _shalatKey = 'shalat_logs';
  static const String _ceramahKey = 'ceramah_logs';
  static const String _infaqKey = 'infaq_logs';

  // ── Shalat Logs ──

  Future<List<ShalatLog>> getShalatLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_shalatKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    return ShalatLog.decodeList(jsonStr);
  }

  Future<void> saveShalatLogs(List<ShalatLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_shalatKey, ShalatLog.encodeList(logs));
  }

  Future<void> updateShalatLog(ShalatLog log) async {
    final logs = await getShalatLogs();
    final index = logs.indexWhere((e) => e.date == log.date);
    if (index != -1) {
      logs[index] = log;
    } else {
      logs.insert(0, log);
    }
    await saveShalatLogs(logs);
  }

  // ── Ceramah Logs ──

  Future<List<CeramahLog>> getCeramahLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_ceramahKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    return CeramahLog.decodeList(jsonStr);
  }

  Future<void> saveCeramahLogs(List<CeramahLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ceramahKey, CeramahLog.encodeList(logs));
  }

  Future<void> addCeramahLog(CeramahLog log) async {
    final logs = await getCeramahLogs();
    logs.insert(0, log);
    await saveCeramahLogs(logs);
  }

  Future<void> deleteCeramahLog(String id) async {
    final logs = await getCeramahLogs();
    logs.removeWhere((e) => e.id == id);
    await saveCeramahLogs(logs);
  }

  // ── Infaq Logs ──

  Future<List<InfaqLog>> getInfaqLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_infaqKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    return InfaqLog.decodeList(jsonStr);
  }

  Future<void> saveInfaqLogs(List<InfaqLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_infaqKey, InfaqLog.encodeList(logs));
  }

  Future<void> addInfaqLog(InfaqLog log) async {
    final logs = await getInfaqLogs();
    logs.insert(0, log);
    await saveInfaqLogs(logs);
  }

  Future<void> deleteInfaqLog(String id) async {
    final logs = await getInfaqLogs();
    logs.removeWhere((e) => e.id == id);
    await saveInfaqLogs(logs);
  }
}
