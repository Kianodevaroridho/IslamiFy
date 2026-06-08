class DoaResponse {
  final List<DoaItem> data;

  DoaResponse({required this.data});

  factory DoaResponse.fromJson(dynamic json) {
    if (json == null) return DoaResponse(data: []);

    if (json is Map<String, dynamic>) {
      // Handle the case where the list is under different possible keys
      final dataField = json['data'] ?? json['results'] ?? json['items'];
      if (dataField is List) {
        return DoaResponse(
          data: dataField
              .map((e) => e != null ? DoaItem.fromJson(Map<String, dynamic>.from(e)) : null)
              .whereType<DoaItem>()
              .toList(),
        );
      }
      // If it's a Map but doesn't have a list, maybe the object itself is the item?
      // Or it's a single item response.
      if (json.containsKey('judul') || json.containsKey('doa')) {
        return DoaResponse(data: [DoaItem.fromJson(json)]);
      }
    }

    if (json is List) {
      return DoaResponse(
        data: json
            .map((e) => e != null ? DoaItem.fromJson(Map<String, dynamic>.from(e)) : null)
            .whereType<DoaItem>()
            .toList(),
      );
    }

    return DoaResponse(data: []);
  }
}

class DoaItem {
  final String judul;
  final String doa;
  final String latin;
  final String artinya;

  DoaItem({
    required this.judul,
    required this.doa,
    required this.latin,
    required this.artinya,
  });

  factory DoaItem.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => (v ?? '').toString().trim();

    // Smart detection: determine which field is the Arabic text vs. the Title
    // Some APIs use 'doa' for title and 'ayat' for Arabic.
    // Others use 'judul' for title and 'doa' for Arabic.
    
    final valJudul = s(json['judul'] ?? json['title'] ?? '');
    final valDoa = s(json['doa'] ?? json['ar'] ?? json['arab'] ?? '');
    final valAyat = s(json['ayat'] ?? '');
    
    String finaljudul = valJudul;
    String finaldoa = valDoa;

    bool isAr(String text) => text.contains(RegExp(r'[\u0600-\u06FF]'));

    if (finaldoa.isNotEmpty && !isAr(finaldoa)) {
      // 'doa' field actually contains a title (no Arabic chars)
      finaljudul = finaldoa; 
      // fallback to 'ayat' for the actual Arabic
      finaldoa = valAyat;
    } else if (finaldoa.isEmpty && isAr(valAyat)) {
      // 'doa' is empty, but 'ayat' has Arabic
      finaldoa = valAyat;
    }

    // Final fallback for title if still empty
    if (finaljudul.isEmpty) finaljudul = s(json['name'] ?? 'Doa');

    final transliteration = s(json['latin'] ?? json['tr'] ?? json['transliteration'] ?? '');
    final translation = s(json['artinya'] ?? json['id'] ?? json['idn'] ?? json['translation'] ?? '');

    return DoaItem(
      judul: finaljudul,
      doa: finaldoa,
      latin: transliteration,
      artinya: translation,
    );
  }
}
