



import 'dart:convert';

class MultiLink {
  String name;
  String url;

  MultiLink({this.name = '', this.url = ''});

  Map<String, dynamic> toMap() => {'name': name, 'url': url};

  factory MultiLink.fromMap(Map<String, dynamic> m) => MultiLink(
    name: m['name']?.toString() ?? '',
    url: m['url']?.toString() ?? '',
  );

  /// پارس کردن JSON String → List<MultiLink>
  /// سازگار با داده‌های قدیمی (URL ساده)
  static List<MultiLink> parseList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => MultiLink.fromMap(Map<String, dynamic>.from(e)))
            .where((l) => l.url.isNotEmpty)   // ← لینک‌های بدون URL رو حذف کن
            .toList();
      }
    } catch (_) {
      // داده قدیمی: یه URL ساده بوده
      return [MultiLink(name: '', url: raw)];
    }
    return [];
  }

  /// تبدیل List<MultiLink> → JSON String
  static String encodeList(List<MultiLink> links) {
    final valid = links.where((l) => l.url.trim().isNotEmpty).toList();
    if (valid.isEmpty) return '';
    return jsonEncode(valid.map((e) => e.toMap()).toList());
  }

  /// چک کردن اینکه این String یه JSON لیست معتبره یا نه
  static bool isJsonList(String? raw) {
    if (raw == null || raw.isEmpty) return false;
    if (!raw.trimLeft().startsWith('[')) return false;
    try {
      final decoded = jsonDecode(raw);
      return decoded is List;
    } catch (_) {
      return false;
    }
  }
}