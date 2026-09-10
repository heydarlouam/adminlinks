// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import 'http.dart';

/// کاربر نهاییِ اپ شما. ایمیل و موبایل هر دو اختیاری‌اند چون دو مسیر ورود
/// کاربرهای متفاوتی می‌سازند: ثبت‌نام با ایمیل، و ورود با کد پیامکی.

/// کاربر نهاییِ اپ شما. ایمیل و موبایل هر دو اختیاری‌اند چون دو مسیر ورود
/// کاربرهای متفاوتی می‌سازند: ثبت‌نام با ایمیل، و ورود با کد پیامکی.
class AuthUser {
  AuthUser({required this.id, required this.role, this.email, this.mobile});
  final String id;
  final String role;
  final String? email;
  final String? mobile;

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
    id: j['id'] as String,
    role: (j['role'] as String?) ?? 'user',
    email: j['email'] as String?,
    mobile: j['mobile'] as String?,
  );
}

/// پروفایل کاربر جاری — همان چیزی که GET /auth/me برمی‌گرداند.
class AuthProfile extends AuthUser {
  AuthProfile({
    required super.id,
    required super.role,
    super.email,
    super.mobile,
    this.createdAt,
    this.lastLoginAt,
    this.mustChangePassword = false,
  });

  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  /// پس از بازنشانی رمز توسط ادمین true می‌شود. اپ باید کاربر را به صفحهٔ
  /// تغییر رمز ببرد، وگرنه او نمی‌فهمد چرا رمز قبلی‌اش کار نمی‌کند.
  final bool mustChangePassword;

  factory AuthProfile.fromJson(Map<String, dynamic> j) => AuthProfile(
    id: j['id'] as String,
    role: (j['role'] as String?) ?? 'user',
    email: j['email'] as String?,
    mobile: j['mobile'] as String?,
    createdAt: parseDate(j['createdAt']),
    lastLoginAt: parseDate(j['lastLoginAt']),
    mustChangePassword: (j['mustChangePassword'] as bool?) ?? false,
  );
}

/// ثبت‌نام، ورود، پروفایل، تغییر رمز و خروج.
///
/// توکن‌ها در حافظهٔ امن سیستم ذخیره می‌شوند و خودتان لازم نیست نگهشان دارید.
class Auth {
  Auth(this._t);
  final Transport _t;
// auth.dart
  Future<AuthUser> signup(String email, String password, {String? pathUrl}) async {
    print(pathUrl);
    final b = await _t.public('POST', '/auth/signup',
        body: {
          'email': email,
          'password': password,
          if (pathUrl != null && pathUrl.isNotEmpty) 'path_url': pathUrl, // ✅ این خط را اضافه کن
        }) as Map<String, dynamic>;
    await _t.saveTokens(b);
    return AuthUser.fromJson(b['user'] as Map<String, dynamic>);
  }
  // Future<AuthUser> signup(String email, String password) async {
  //   final b = await _t.public('POST', '/auth/signup',
  //       body: {'email': email, 'password': password}) as Map<String, dynamic>;
  //   await _t.saveTokens(b);
  //   return AuthUser.fromJson(b['user'] as Map<String, dynamic>);
  // }

  Future<AuthUser> login(String email, String password) async {
    final b = await _t.public('POST', '/auth/login',
        body: {'email': email, 'password': password}) as Map<String, dynamic>;
    await _t.saveTokens(b);
    return AuthUser.fromJson(b['user'] as Map<String, dynamic>);
  }

  /// ارسال کد یک‌بارمصرف. شماره را محلی («۰۹۱۲…») هم می‌توانید بدهید.
  Future<void> sendOtp(String mobile) =>
      _t.public('POST', '/auth/otp/send', body: {'mobile': mobile});

  /// ورود با کد. اگر کاربری با این شماره نباشد، ساخته می‌شود.
  Future<AuthUser> verifyOtp(String mobile, String code) async {
    final b = await _t.public('POST', '/auth/otp/verify',
        body: {'mobile': mobile, 'code': code}) as Map<String, dynamic>;
    await _t.saveTokens(b);
    return AuthUser.fromJson(b['user'] as Map<String, dynamic>);
  }

  /// «رمزم را فراموش کردم»: مالکیت شماره را با کد اثبات می‌کند، نه با رمز قبلی.
  /// همهٔ نشست‌های دیگر بسته می‌شوند.
  Future<AuthUser> resetPassword(String mobile, String code, String newPassword) async {
    final b = await _t.public('POST', '/auth/password/reset', body: {
      'mobile': mobile,
      'code': code,
      'new_password': newPassword,
    }) as Map<String, dynamic>;
    await _t.saveTokens(b);
    return AuthUser.fromJson(b['user'] as Map<String, dynamic>);
  }

  Future<AuthProfile> me() async =>
      AuthProfile.fromJson(await _t.authed('GET', '/auth/me') as Map<String, dynamic>);

  /// تغییر رمز خودِ کاربر. بقیهٔ نشست‌ها بسته می‌شوند و توکن تازه برمی‌گردد،
  /// پس اپ از کار نمی‌افتد. برای حسابی که با کد پیامکی ساخته شده و رمزی ندارد،
  /// [currentPassword] را خالی بگذارید.
  Future<void> changePassword({String currentPassword = '', required String newPassword}) async {
    final b = await _t.authed('POST', '/auth/password', body: {
      'current_password': currentPassword,
      'new_password': newPassword,
    }) as Map<String, dynamic>;
    await _t.saveTokens(b);
  }

  /// توکن‌های تمدید سمت سرور باطل می‌شوند. توکن دسترسی تا پایان عمر کوتاهش
  /// معتبر می‌ماند، پس محلی هم پاکش می‌کنیم.
  Future<void> logout() async {
    try {
      await _t.authed('POST', '/auth/logout');
    } finally {
      await _t.clearTokens();
    }
  }
}
