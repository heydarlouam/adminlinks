// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// مقدارهای مجاز `role`.
enum UserRole {
  /// مدیر
  admin('admin'),
  /// کاربر
  user('user'),
  ;

  const UserRole(this.wire);

  /// مقداری که روی سیم رد و بدل می‌شود.
  final String wire;

  /// اگر مقداری بیاید که این نسخه نمی‌شناسد null برمی‌گردد — یعنی
  /// schema بعد از تولید این پکیج گزینهٔ تازه گرفته و باید دوباره دانلودش کنید.
  static UserRole? fromWire(Object? v) {
    for (final e in UserRole.values) {
      if (e.wire == v) return e;
    }
    return null;
  }
}

/// کاربران
class User {
  User({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.email,
    this.mobile,
    this.lastLoginAt,
    this.role,
    this.pathUrl,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// ایمیل
  final String? email;
  /// موبایل
  final String? mobile;
  /// آخرین ورود
  final DateTime? lastLoginAt;
  /// نقش
  final UserRole? role;
  /// path_url
  final String? pathUrl;

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'] as String,
    createdAt: parseDate(j['createdAt'])!,
    updatedAt: parseDate(j['updatedAt'])!,
    email: j['email'] as String?,
    mobile: j['mobile'] as String?,
    lastLoginAt: parseDate(j['last_login_at']),
    role: UserRole.fromWire(j['role']),
    pathUrl: j['path_url'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': formatDate(createdAt),
    'updatedAt': formatDate(updatedAt),
    'email': email,
    'mobile': mobile,
    'last_login_at': formatDate(lastLoginAt),
    'role': role?.wire,
    'path_url': pathUrl,
  };
}

/// ورودی ساخت یا ویرایش `user`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class UserInput {
  UserInput({
    this.email,
    this.mobile,
    this.lastLoginAt,
    this.role,
    this.pathUrl,
  });

  /// ایمیل
  final String? email;
  /// موبایل
  final String? mobile;
  /// آخرین ورود
  final DateTime? lastLoginAt;
  /// نقش
  final UserRole? role;
  /// path_url
  final String? pathUrl;

  Map<String, dynamic> toJson() => {
    if (email != null) 'email': email,
    if (mobile != null) 'mobile': mobile,
    if (lastLoginAt != null) 'last_login_at': formatDate(lastLoginAt),
    if (role != null) 'role': role?.wire,
    if (pathUrl != null) 'path_url': pathUrl,
  };
}
