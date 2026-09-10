// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// verifications
class Verifications {
  Verifications({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.name,
    this.link,
    this.logo,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// name
  final String? name;
  /// link
  final String? link;
  /// logo
  final String? logo;

  factory Verifications.fromJson(Map<String, dynamic> j) => Verifications(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        name: j['name'] as String?,
        link: j['link'] as String?,
        logo: j['logo'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'name': name,
        'link': link,
        'logo': logo,
      };
}

/// ورودی ساخت یا ویرایش `verifications`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class VerificationsInput {
  VerificationsInput({
    this.name,
    this.link,
    this.logo,
  });

  /// name
  final String? name;
  /// link
  final String? link;
  /// logo
  final String? logo;

  Map<String, dynamic> toJson() => {
        if (name != null) 'name': name,
        if (link != null) 'link': link,
        if (logo != null) 'logo': logo,
      };
}
