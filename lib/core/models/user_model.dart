import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// User profile model (table `profiles`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class UserModel {
  const UserModel({
    this.id = '',
    this.userId = '',
    this.fullname = '',
    this.brandName = '',
    this.bio = '',
    this.pathUrl = '',
    this.phone = '',
    this.logoUrl = '',
    this.domainUrl = '',
    this.expireDate = '',
    this.visit = 0,
    this.changeLogoColor = false,
    this.saveContact = false,
    this.viewPhoneNumber = false,
    this.pageType = const [],
    this.fonts = 'vazir',
    this.createdAt = '',
    this.apikeyPanel = '',
  });

  final String id;
  final String userId;
  final String fullname;
  final String brandName;
  final String bio;
  final String pathUrl;
  final String phone;
  final String logoUrl;
  final String domainUrl;
  final String expireDate;
  final int visit;
  final bool changeLogoColor;
  final bool saveContact;
  final bool viewPhoneNumber;
  final List<String> pageType;
  final String fonts;
  final String createdAt;
  final String apikeyPanel;

  String get pageTypeString => pageType.join(',');

  UserModel copyWith({
    String? id,
    String? userId,
    String? fullname,
    String? brandName,
    String? bio,
    String? pathUrl,
    String? phone,
    String? logoUrl,
    String? domainUrl,
    String? expireDate,
    int? visit,
    bool? changeLogoColor,
    bool? saveContact,
    bool? viewPhoneNumber,
    String? fonts,
    String? createdAt,
    String? apikeyPanel,
    List<String>? pageType,
  }) {
    return UserModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fullname: fullname ?? this.fullname,
      brandName: brandName ?? this.brandName,
      bio: bio ?? this.bio,
      pathUrl: pathUrl ?? this.pathUrl,
      phone: phone ?? this.phone,
      logoUrl: logoUrl ?? this.logoUrl,
      domainUrl: domainUrl ?? this.domainUrl,
      expireDate: expireDate ?? this.expireDate,
      visit: visit ?? this.visit,
      changeLogoColor: changeLogoColor ?? this.changeLogoColor,
      saveContact: saveContact ?? this.saveContact,
      viewPhoneNumber: viewPhoneNumber ?? this.viewPhoneNumber,
      pageType: pageType ?? this.pageType,
      fonts: fonts ?? this.fonts,
      createdAt: createdAt ?? this.createdAt,
      apikeyPanel: apikeyPanel ?? this.apikeyPanel,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    final pageTypeRaw = map['page_type'] ?? map['pageType'];
    final fontsRaw = map['fonts'] ?? map['font'];

    return UserModel(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? map['userId']?.toString() ?? '',
      fullname: map['fullname']?.toString() ?? '',
      brandName: map['brand_name']?.toString() ?? '',
      bio: map['bio']?.toString() ?? '',
      pathUrl: map['path_url']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      logoUrl: map['logo_url']?.toString() ?? '',
      domainUrl: map['domain_url']?.toString() ?? '',
      expireDate: map['expire_date']?.toString() ?? '',
      visit: map['visit'] is int
          ? map['visit']
          : int.tryParse(map['visit']?.toString() ?? '0') ?? 0,
      changeLogoColor: map['change_logo_color'] == true,
      saveContact: map['save_contact'] == true,
      viewPhoneNumber: map['view_phone_number'] == true,
      pageType: _parseStringList(pageTypeRaw),
      fonts: _firstFont(fontsRaw),
      createdAt: map['created_at']?.toString() ?? '',
      apikeyPanel: map['apikey_panel']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// معادلِ ردیفِ جدول `profiles` (شکلِ خامِ دیتابیس).
  ///
  /// توجه: ستون `page_type` در دیتابیس یک TEXT جدا شده با کاما است
  /// (مثل `'profile,menu,portfolio'`)، ولی `toJson()` آن را به‌صورت
  /// `List<String>` emits می‌کند. صفحاتی که با `Map<String, dynamic>`
  /// کار می‌کنند (مثل مدیریت کاربران) انتظار همان رشتهٔ جدا شده با
  /// کاما را دارند، پس اینجا آن را تبدیل می‌کنیم.
  Map<String, dynamic> toMap() {
    final map = toJson();
    map['page_type'] = pageTypeString;
    return map;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    return value
        .toString()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  static String _firstFont(dynamic value) {
    if (value == null || value.toString().isEmpty) return 'vazir';
    if (value is List && value.isNotEmpty) {
      return value.first.toString();
    }
    return value.toString().split(',').first.trim();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  @override
  String toString() =>
      'UserModel(id: $id, fullname: $fullname, pathUrl: $pathUrl)';
}
