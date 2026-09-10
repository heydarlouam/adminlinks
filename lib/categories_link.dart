// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// مقدارهای مجاز `type`.
enum CategoriesLinkType {
  /// social
  social('social'),
  /// messenger
  messenger('messenger'),
  /// card
  card('card'),
  /// address
  address('address'),
  /// video
  video('video'),
  /// audio
  audio('audio'),
  /// custom
  custom('custom'),
  ;

  const CategoriesLinkType(this.wire);

  /// مقداری که روی سیم رد و بدل می‌شود.
  final String wire;

  /// اگر مقداری بیاید که این نسخه نمی‌شناسد null برمی‌گردد — یعنی
  /// schema بعد از تولید این پکیج گزینهٔ تازه گرفته و باید دوباره دانلودش کنید.
  static CategoriesLinkType? fromWire(Object? v) {
    for (final e in CategoriesLinkType.values) {
      if (e.wire == v) return e;
    }
    return null;
  }
}

/// categories_link
class CategoriesLink {
  CategoriesLink({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.type,
    this.nameFa,
    this.iconUrl,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// type
  final CategoriesLinkType? type;
  /// name_fa
  final String? nameFa;
  /// icon_url
  final String? iconUrl;

  factory CategoriesLink.fromJson(Map<String, dynamic> j) => CategoriesLink(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        type: CategoriesLinkType.fromWire(j['type']),
        nameFa: j['name_fa'] as String?,
        iconUrl: j['icon_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'type': type?.wire,
        'name_fa': nameFa,
        'icon_url': iconUrl,
      };
}

/// ورودی ساخت یا ویرایش `categories_link`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class CategoriesLinkInput {
  CategoriesLinkInput({
    this.type,
    this.nameFa,
    this.iconUrl,
  });

  /// type
  final CategoriesLinkType? type;
  /// name_fa
  final String? nameFa;
  /// icon_url
  final String? iconUrl;

  Map<String, dynamic> toJson() => {
        if (type != null) 'type': type?.wire,
        if (nameFa != null) 'name_fa': nameFa,
        if (iconUrl != null) 'icon_url': iconUrl,
      };
}
