// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// profile_links
class ProfileLinks {
  ProfileLinks({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.iconUrl,
    this.nameFa,
    this.linkUrl,
    this.type,
    this.visit,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// icon_url
  final String? iconUrl;
  /// name_fa
  final String? nameFa;
  /// link_url
  final String? linkUrl;
  /// type
  final String? type;
  /// visit
  final double? visit;
  /// شناسهٔ profiles
  final String? profilesId;

  factory ProfileLinks.fromJson(Map<String, dynamic> j) => ProfileLinks(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        iconUrl: j['icon_url'] as String?,
        nameFa: j['name_fa'] as String?,
        linkUrl: j['link_url'] as String?,
        type: j['type'] as String?,
        visit: (j['visit'] as num?)?.toDouble(),
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'icon_url': iconUrl,
        'name_fa': nameFa,
        'link_url': linkUrl,
        'type': type,
        'visit': visit,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `profile_links`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class ProfileLinksInput {
  ProfileLinksInput({
    this.iconUrl,
    this.nameFa,
    this.linkUrl,
    this.type,
    this.visit,
    this.profilesId,
  });

  /// icon_url
  final String? iconUrl;
  /// name_fa
  final String? nameFa;
  /// link_url
  final String? linkUrl;
  /// type
  final String? type;
  /// visit
  final double? visit;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (iconUrl != null) 'icon_url': iconUrl,
        if (nameFa != null) 'name_fa': nameFa,
        if (linkUrl != null) 'link_url': linkUrl,
        if (type != null) 'type': type,
        if (visit != null) 'visit': visit,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
