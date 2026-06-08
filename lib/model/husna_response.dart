class HusnaResponse {
  final bool status;
  final List<HusnaItem> data;

  HusnaResponse({required this.status, required this.data});

  factory HusnaResponse.fromJson(Map<String, dynamic> json) {
    return HusnaResponse(
      status: json['status'] ?? false,
      data: (json['data'] as List?)?.map((e) => HusnaItem.fromJson(e)).toList() ?? [],
    );
  }
}

class HusnaItem {
  final String id;
  final String arab;
  final String latin;
  final String indo;

  HusnaItem({
    required this.id,
    required this.arab,
    required this.latin,
    required this.indo,
  });

  factory HusnaItem.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => (v ?? '').toString();
    return HusnaItem(
      id: s(json['id']),
      arab: s(json['arab']),
      latin: s(json['latin']),
      indo: s(json['indo']),
    );
  }
}
