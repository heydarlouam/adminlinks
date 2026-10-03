import 'package:injectable/injectable.dart';

import '../../../core/models/arvan_config_model.dart';
import '../../../core/models/user_model.dart';
import 'access_local_storage.dart';
import 'arvan_local_storage.dart';
import 'expiry_local_storage.dart';
import 'role_local_storage.dart';
import 'user_local_storage.dart';

/// 💾 دیتاسورسِ محلی — حافظهٔ آفلاین برنامه (SharedPreferences).
///
/// این لایه عملیات خواندن/نوشتن حافظهٔ محلی را پوشش می‌دهد و
/// مسئولیت‌ها را به کلاس‌های تخصصی‌تر تفکیک‌شده واگذار می‌کند:
/// [UserLocalStorage]، [RoleLocalStorage]، [AccessLocalStorage]،
/// [ArvanLocalStorage] و [ExpiryLocalStorage].
abstract class LocalDataSource {
  /// ذخیرهٔ کامل سشن کاربر پس از ورود.
  Future<void> saveUserSession(UserModel user);

  /// ذخیرهٔ apikey_panel کاربر.
  Future<void> setApiKeyPanel(String apiKeyPanel);

  /// ذخیرهٔ نقش کاربر (admin/user).
  Future<void> setUserRole(String role);

  /// ذخیرهٔ تنظیمات فضای ابری Arvan.
  Future<void> saveArvanConfig(ArvanConfigModel config);

  /// پاک کردن تنظیمات Arvan.
  Future<void> clearArvanConfig();

  /// پاک کردن کامل حافظهٔ محلی.
  Future<void> clearAll();

  /// آیا کاربر وارد شده است؟
  bool get isLoggedIn;

  /// نقش کاربر.
  String get userRole;

  /// آیا کاربر ادمین است؟
  bool get isAdmin;

  /// apikey_panel کاربر.
  String get apiKeyPanel;

  /// پروفایل کاربر از حافظهٔ محلی.
  UserModel get currentUser;

  /// تنظیمات Arvan از حافظهٔ محلی.
  ArvanConfigModel get arvanConfig;

  /// تاریخ انقضای اشتراک.
  String get expireDate;

  /// لیست دسترسی‌های صفحه.
  List<String> get pageType;

  /// تاریخ ساخت پروفایل (برای محاسبهٔ پیشرفت اعتبار).
  Future<void> setUserCreatedAt(String createdAt);

  /// تاریخ ساخت پروفایل.
  DateTime? get userCreatedAt;
}

/// 💾 پیاده‌سازیِ دیتاسورسِ محلی.
@LazySingleton(as: LocalDataSource)
class LocalDataSourceImpl implements LocalDataSource {
  LocalDataSourceImpl(
    this._userStorage,
    this._roleStorage,
    this._accessStorage,
    this._arvanStorage,
    this._expiryStorage,
  );

  final UserLocalStorage _userStorage;
  final RoleLocalStorage _roleStorage;
  final AccessLocalStorage _accessStorage;
  final ArvanLocalStorage _arvanStorage;
  final ExpiryLocalStorage _expiryStorage;

  @override
  Future<void> saveUserSession(UserModel user) async {
    await _userStorage.saveUserSession(
      userId: user.id,
      email: user.userId,
      fullName: user.fullname,
      brandName: user.brandName,
      phone: user.phone,
      pathUrl: user.pathUrl,
      logoUrl: user.logoUrl,
      bio: user.bio,
      domainUrl: user.domainUrl,
      font: user.fonts,
      pageType: user.pageType,
      visit: user.visit,
      changeLogoColor: user.changeLogoColor,
      saveContact: user.saveContact,
      viewPhoneNumber: user.viewPhoneNumber,
      expireDate: user.expireDate,
      createdAt: user.createdAt,
      documentId: user.id,
    );
  }

  @override
  Future<void> setApiKeyPanel(String apiKeyPanel) =>
      _roleStorage.setApiKeyPanel(apiKeyPanel);

  @override
  Future<void> setUserRole(String role) => _roleStorage.setUserRole(role);

  @override
  Future<void> saveArvanConfig(ArvanConfigModel config) {
    return _arvanStorage.saveArvanConfig(
      accessKey: config.accessKey,
      secretKey: config.secretKey,
      bucket: config.bucket,
      region: config.region,
      endpoint: config.endpoint,
      publicBaseUrl: config.publicBaseUrl,
      profileId: config.profileId,
      apiKeyPanel: config.apiKeyPanel,
    );
  }

  @override
  Future<void> clearArvanConfig() => _arvanStorage.clearArvanConfig();

  @override
  Future<void> clearAll() => _userStorage.clearAll();

  @override
  bool get isLoggedIn => _userStorage.isLoggedIn;

  @override
  String get userRole => _roleStorage.userRole;

  @override
  bool get isAdmin => _roleStorage.isAdmin;

  @override
  String get apiKeyPanel => _roleStorage.apiKeyPanel;

  @override
  UserModel get currentUser => _userStorage.currentUser;

  @override
  ArvanConfigModel get arvanConfig => _arvanStorage.arvanConfig;

  @override
  String get expireDate => _expiryStorage.expireDate;

  @override
  List<String> get pageType => _accessStorage.userPageType;

  @override
  Future<void> setUserCreatedAt(String createdAt) =>
      _expiryStorage.setUserCreatedAt(createdAt);

  @override
  DateTime? get userCreatedAt => _expiryStorage.userCreatedAt;
}
