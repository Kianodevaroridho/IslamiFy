import 'dart:convert';

// ── Model Laporan Shalat ──
class ShalatLog {
  final String date; // "2026-05-24"
  bool subuh;
  bool dzuhur;
  bool ashar;
  bool maghrib;
  bool isya;

  ShalatLog({
    required this.date,
    this.subuh = false,
    this.dzuhur = false,
    this.ashar = false,
    this.maghrib = false,
    this.isya = false,
  });

  int get completedCount {
    int count = 0;
    if (subuh) count++;
    if (dzuhur) count++;
    if (ashar) count++;
    if (maghrib) count++;
    if (isya) count++;
    return count;
  }

  bool get isComplete => completedCount == 5;

  Map<String, dynamic> toJson() => {
        'date': date,
        'subuh': subuh,
        'dzuhur': dzuhur,
        'ashar': ashar,
        'maghrib': maghrib,
        'isya': isya,
      };

  factory ShalatLog.fromJson(Map<String, dynamic> json) => ShalatLog(
        date: json['date'] ?? '',
        subuh: json['subuh'] ?? false,
        dzuhur: json['dzuhur'] ?? false,
        ashar: json['ashar'] ?? false,
        maghrib: json['maghrib'] ?? false,
        isya: json['isya'] ?? false,
      );

  static String encodeList(List<ShalatLog> logs) =>
      jsonEncode(logs.map((e) => e.toJson()).toList());

  static List<ShalatLog> decodeList(String jsonStr) {
    final List<dynamic> list = jsonDecode(jsonStr);
    return list.map((e) => ShalatLog.fromJson(e)).toList();
  }
}

// ── Model Catatan Ceramah ──
class CeramahLog {
  final String id;
  final String judul;
  final String penceramah;
  final String tanggal; // "2026-05-24"
  final String catatan;

  CeramahLog({
    required this.id,
    required this.judul,
    required this.penceramah,
    required this.tanggal,
    this.catatan = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'penceramah': penceramah,
        'tanggal': tanggal,
        'catatan': catatan,
      };

  factory CeramahLog.fromJson(Map<String, dynamic> json) => CeramahLog(
        id: json['id'] ?? '',
        judul: json['judul'] ?? '',
        penceramah: json['penceramah'] ?? '',
        tanggal: json['tanggal'] ?? '',
        catatan: json['catatan'] ?? '',
      );

  static String encodeList(List<CeramahLog> logs) =>
      jsonEncode(logs.map((e) => e.toJson()).toList());

  static List<CeramahLog> decodeList(String jsonStr) {
    final List<dynamic> list = jsonDecode(jsonStr);
    return list.map((e) => CeramahLog.fromJson(e)).toList();
  }
}

// ── Model Catatan Infaq ──
class InfaqLog {
  final String id;
  final double jumlah;
  final String tanggal; // "2026-05-24"
  final String keterangan;
  final String kategori; // "Masjid", "Yatim", "Fakir Miskin", "Lainnya"

  InfaqLog({
    required this.id,
    required this.jumlah,
    required this.tanggal,
    this.keterangan = '',
    this.kategori = 'Lainnya',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'jumlah': jumlah,
        'tanggal': tanggal,
        'keterangan': keterangan,
        'kategori': kategori,
      };

  factory InfaqLog.fromJson(Map<String, dynamic> json) => InfaqLog(
        id: json['id'] ?? '',
        jumlah: (json['jumlah'] ?? 0).toDouble(),
        tanggal: json['tanggal'] ?? '',
        keterangan: json['keterangan'] ?? '',
        kategori: json['kategori'] ?? 'Lainnya',
      );

  static String encodeList(List<InfaqLog> logs) =>
      jsonEncode(logs.map((e) => e.toJson()).toList());

  static List<InfaqLog> decodeList(String jsonStr) {
    final List<dynamic> list = jsonDecode(jsonStr);
    return list.map((e) => InfaqLog.fromJson(e)).toList();
  }
}
