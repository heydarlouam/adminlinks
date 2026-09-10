// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// مقدارهای مجاز `type`.
enum ProfileCategoriesType {
  /// portfolio
  portfolio('portfolio'),
  /// menu
  menu('menu'),
  ;

  const ProfileCategoriesType(this.wire);

  /// مقداری که روی سیم رد و بدل می‌شود.
  final String wire;

  /// اگر مقداری بیاید که این نسخه نمی‌شناسد null برمی‌گردد — یعنی
  /// schema بعد از تولید این پکیج گزینهٔ تازه گرفته و باید دوباره دانلودش کنید.
  static ProfileCategoriesType? fromWire(Object? v) {
    for (final e in ProfileCategoriesType.values) {
      if (e.wire == v) return e;
    }
    return null;
  }
}

/// profile_categories
class ProfileCategories {
  ProfileCategories({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.nameFa,
    this.type,
    this.isActive,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// name_fa
  final String? nameFa;
  /// type
  final ProfileCategoriesType? type;
  /// is_active
  final bool? isActive;
  /// شناسهٔ profiles
  final String? profilesId;

  factory ProfileCategories.fromJson(Map<String, dynamic> j) => ProfileCategories(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        nameFa: j['name_fa'] as String?,
        type: ProfileCategoriesType.fromWire(j['type']),
        isActive: j['is_active'] as bool?,
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'name_fa': nameFa,
        'type': type?.wire,
        'is_active': isActive,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `profile_categories`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class ProfileCategoriesInput {
  ProfileCategoriesInput({
    this.nameFa,
    this.type,
    this.isActive,
    this.profilesId,
  });

  /// name_fa
  final String? nameFa;
  /// type
  final ProfileCategoriesType? type;
  /// is_active
  final bool? isActive;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (nameFa != null) 'name_fa': nameFa,
        if (type != null) 'type': type?.wire,
        if (isActive != null) 'is_active': isActive,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
