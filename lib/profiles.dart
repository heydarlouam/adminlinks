// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// profiles
class Profiles {
  Profiles({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.fullname,
    this.brandName,
    this.bio,
    this.pathUrl,
    this.phone,
    this.logoUrl,
    this.domainUrl,
    this.expireDate,
    this.visit,
    this.changeLogoColor,
    this.saveContact,
    this.viewPhoneNumber,
    this.pageType,
    this.fonts,
    this.pass,
    this.userId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// fullname
  final String? fullname;
  /// brand_name
  final String? brandName;
  /// bio
  final String? bio;
  /// path_url
  final String? pathUrl;
  /// phone
  final String? phone;
  /// logo_url
  final String? logoUrl;
  /// domain_url
  final String? domainUrl;
  /// expire_date
  final String? expireDate;
  /// visit
  final double? visit;
  /// change_logo_color
  final bool? changeLogoColor;
  /// save_contact
  final bool? saveContact;
  /// view_phone_number
  final bool? viewPhoneNumber;
  /// page_type
  final String? pageType;
  /// fonts
  final String? fonts;
  /// pass
  final String? pass;
  /// شناسهٔ کاربران
  final String? userId;

  factory Profiles.fromJson(Map<String, dynamic> j) => Profiles(
    id: j['id'] as String,
    createdAt: parseDate(j['createdAt'])!,
    updatedAt: parseDate(j['updatedAt'])!,
    fullname: j['fullname'] as String?,
    brandName: j['brand_name'] as String?,
    bio: j['bio'] as String?,
    pathUrl: j['path_url'] as String?,
    phone: j['phone'] as String?,
    logoUrl: j['logo_url'] as String?,
    domainUrl: j['domain_url'] as String?,
    expireDate: j['expire_date'] as String?,
    visit: (j['visit'] as num?)?.toDouble(),
    changeLogoColor: j['change_logo_color'] as bool?,
    saveContact: j['save_contact'] as bool?,
    viewPhoneNumber: j['view_phone_number'] as bool?,
    pageType: j['page_type'] as String?,
    fonts: j['fonts'] as String?,
    pass: j['pass'] as String?,
    userId: j['user_id'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': formatDate(createdAt),
    'updatedAt': formatDate(updatedAt),
    'fullname': fullname,
    'brand_name': brandName,
    'bio': bio,
    'path_url': pathUrl,
    'phone': phone,
    'logo_url': logoUrl,
    'domain_url': domainUrl,
    'expire_date': expireDate,
    'visit': visit,
    'change_logo_color': changeLogoColor,
    'save_contact': saveContact,
    'view_phone_number': viewPhoneNumber,
    'page_type': pageType,
    'fonts': fonts,
    'pass': pass,
    'user_id': userId,
  };
}

/// ورودی ساخت یا ویرایش `profiles`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class ProfilesInput {
  ProfilesInput({
    this.fullname,
    this.brandName,
    this.bio,
    this.pathUrl,
    this.phone,
    this.logoUrl,
    this.domainUrl,
    this.expireDate,
    this.visit,
    this.changeLogoColor,
    this.saveContact,
    this.viewPhoneNumber,
    this.pageType,
    this.fonts,
    this.pass,
    this.userId,
  });

  /// fullname
  final String? fullname;
  /// brand_name
  final String? brandName;
  /// bio
  final String? bio;
  /// path_url
  final String? pathUrl;
  /// phone
  final String? phone;
  /// logo_url
  final String? logoUrl;
  /// domain_url
  final String? domainUrl;
  /// expire_date
  final String? expireDate;
  /// visit
  final double? visit;
  /// change_logo_color
  final bool? changeLogoColor;
  /// save_contact
  final bool? saveContact;
  /// view_phone_number
  final bool? viewPhoneNumber;
  /// page_type
  final String? pageType;
  /// fonts
  final String? fonts;
  /// pass
  final String? pass;
  /// شناسهٔ کاربران
  final String? userId;

  Map<String, dynamic> toJson() => {
    if (fullname != null) 'fullname': fullname,
    if (brandName != null) 'brand_name': brandName,
    if (bio != null) 'bio': bio,
    if (pathUrl != null) 'path_url': pathUrl,
    if (phone != null) 'phone': phone,
    if (logoUrl != null) 'logo_url': logoUrl,
    if (domainUrl != null) 'domain_url': domainUrl,
    if (expireDate != null) 'expire_date': expireDate,
    if (visit != null) 'visit': visit,
    if (changeLogoColor != null) 'change_logo_color': changeLogoColor,
    if (saveContact != null) 'save_contact': saveContact,
    if (viewPhoneNumber != null) 'view_phone_number': viewPhoneNumber,
    if (pageType != null) 'page_type': pageType,
    if (fonts != null) 'fonts': fonts,
    if (pass != null) 'pass': pass,
    if (userId != null) 'user_id': userId,
  };
}
