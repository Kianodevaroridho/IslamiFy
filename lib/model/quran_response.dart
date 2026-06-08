class QuranSurahResponse {
  final bool status;
  final List<QuranSurah> data;

  QuranSurahResponse({required this.status, required this.data});

  factory QuranSurahResponse.fromJson(Map<String, dynamic> json) {
    var rawData = json['data'];
    List<QuranSurah> list = [];
    if (rawData is List) {
      list = rawData.map((e) => QuranSurah.fromJson(e)).toList();
    }
    return QuranSurahResponse(
      status: json['status'] ?? false,
      data: list,
    );
  }
}

class QuranSurah {
  final String number;
  final String nameId;
  final String nameShort;
  final String numberOfVerses;
  final String revelationId;
  final String translationId;
  final String audioUrl;
  final String tafsir;

  QuranSurah({
    required this.number,
    required this.nameId,
    required this.nameShort,
    required this.numberOfVerses,
    required this.revelationId,
    required this.translationId,
    required this.audioUrl,
    required this.tafsir,
  });

  factory QuranSurah.fromJson(Map<String, dynamic> json) {
    return QuranSurah(
      number: json['number']?.toString() ?? '',
      nameId: json['name_id']?.toString() ?? '',
      nameShort: json['name_short']?.toString() ?? '',
      numberOfVerses: json['number_of_verses']?.toString() ?? '',
      revelationId: json['revelation_id']?.toString() ?? '',
      translationId: json['translation_id']?.toString() ?? '',
      audioUrl: json['audio_url']?.toString() ?? '',
      tafsir: json['tafsir']?.toString() ?? '',
    );
  }
}

class QuranAyatResponse {
  final bool status;
  final List<QuranAyat> data;
  final String? message;

  QuranAyatResponse({required this.status, required this.data, this.message});

  factory QuranAyatResponse.fromJson(Map<String, dynamic> json) {
    var rawData = json['data'];
    List<QuranAyat> list = [];
    if (rawData is List) {
      list = rawData.map((e) => QuranAyat.fromJson(e)).toList();
    } else if (rawData is Map<String, dynamic>) {
      list = [QuranAyat.fromJson(rawData)];
    }

    return QuranAyatResponse(
      status: json['status'] ?? false,
      data: list,
      message: json['message']?.toString(),
    );
  }
}

class QuranAyat {
  final String ayah;
  final String arab;
  final String latin;
  final String text;

  QuranAyat({
    required this.ayah,
    required this.arab,
    required this.latin,
    required this.text,
  });

  factory QuranAyat.fromJson(Map<String, dynamic> json) {
    return QuranAyat(
      ayah: json['ayah']?.toString() ?? '',
      arab: json['arab']?.toString() ?? '',
      latin: json['latin']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
    );
  }
}
