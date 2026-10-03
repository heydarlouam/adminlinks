import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/user_model.dart';
import 'prefs_holder.dart';

/// 💳 دیتاسورسِ محلیِ اطلاعاتِ کاربر و سشن.
///
/// مسئولیت: خواندن/نوشتن پروفایل کاربر جاری در SharedPreferences
/// (نام، برند، تلفن، مسیر، لوگو، بیو، دامنه، فونت، تعداد بازدید،
/// پرچم‌های نمایش، تاریخ انقضا، شناسهٔ سند و وضعیت ورود).
///
/// consumers: پروفایل، داشبورد، دراور، صفحه‌های لیست (برای خواندن
/// `userId` و فیلدهای نمایشی) و `LocalDataSourceImpl`.
@LazySingleton()
class UserLocalStorage {
  const UserLocalStorage();

  SharedPreferences get _prefs => PrefsHolder.instance;

  // ============================================================
  // ذخیرهٔ کامل سشن کاربر پس از ورود
  // ============================================================

  /// ذخیرهٔ کامل اطلاعات کاربر در حافظهٔ محلی.
  Future<void> saveUserSession({
    required String userId,
    required String email,
    required String fullName,
    required String phone,
    required String pathUrl,
    required String documentId,
    String brandName = '',
    String logoUrl = '',
    String bio = '',
    String domainUrl = '',
    String font = 'vazir',
    List<String> pageType = const [],
    int visit = 0,
    bool changeLogoColor = false,
    bool saveContact = false,
    bool viewPhoneNumber = false,
    String expireDate = '',
    String createdAt = '',
  }) async {
    final prefs = _prefs;
    await prefs.setString(LocalStorageKeys.userId, userId);
    await prefs.setString(LocalStorageKeys.userEmail, email);
    await prefs.setString(LocalStorageKeys.userFullName, fullName);
    await prefs.setString(LocalStorageKeys.userBrandName, brandName);
    await prefs.setString(LocalStorageKeys.userPhone, phone);
    await prefs.setString(LocalStorageKeys.userPathUrl, pathUrl);
    await prefs.setString(LocalStorageKeys.userLogoUrl, logoUrl);
    await prefs.setString(LocalStorageKeys.userBio, bio);
    await prefs.setString(LocalStorageKeys.userDomainUrl, domainUrl);
    await prefs.setString(LocalStorageKeys.userFont, font);
    await prefs.setStringList(LocalStorageKeys.userPageType, pageType);
    await prefs.setInt(LocalStorageKeys.userVisit, visit);
    await prefs.setBool(LocalStorageKeys.userChangeLogoColor, changeLogoColor);
    await prefs.setBool(LocalStorageKeys.userSaveContact, saveContact);
    await prefs.setBool(LocalStorageKeys.userViewPhoneNumber, viewPhoneNumber);
    await prefs.setString(LocalStorageKeys.userExpireDate, expireDate);
    await prefs.setString(LocalStorageKeys.documentId, documentId);
    await prefs.setBool(LocalStorageKeys.isLoggedIn, true);

    // تاریخ ساخت پروفایل (برای محاسبهٔ درصد پیشرفت اعتبار).
    if (createdAt.isEmpty) {
      await prefs.remove(LocalStorageKeys.userCreatedAt);
    } else {
      await prefs.setString(LocalStorageKeys.userCreatedAt, createdAt);
    }
  }

  /// پاک کردن کامل حافظهٔ محلی (خروج از حساب).
  Future<void> clearAll() async => await _prefs.clear();

  // ============================================================
  // Getters — همگام، مناسب استفاده در build()
  // ============================================================

  String get userId => _prefs.getString(LocalStorageKeys.userId) ?? '';

  String get userEmail => _prefs.getString(LocalStorageKeys.userEmail) ?? '';

  String get userFullName =>
      _prefs.getString(LocalStorageKeys.userFullName) ?? '';

  String get userBrandName =>
      _prefs.getString(LocalStorageKeys.userBrandName) ?? '';

  String get userPhone => _prefs.getString(LocalStorageKeys.userPhone) ?? '';

  String get userPathUrl =>
      _prefs.getString(LocalStorageKeys.userPathUrl) ?? '';

  String get userLogoUrl =>
      _prefs.getString(LocalStorageKeys.userLogoUrl) ?? '';

  String get userBio => _prefs.getString(LocalStorageKeys.userBio) ?? '';

  String get userDomainUrl =>
      _prefs.getString(LocalStorageKeys.userDomainUrl) ?? '';

  String get userFont => _prefs.getString(LocalStorageKeys.userFont) ?? 'vazir';

  List<String> get userPageType =>
      _prefs.getStringList(LocalStorageKeys.userPageType) ?? [];

  int get userVisit => _prefs.getInt(LocalStorageKeys.userVisit) ?? 0;

  bool get userChangeLogoColor =>
      _prefs.getBool(LocalStorageKeys.userChangeLogoColor) ?? false;

  bool get userSaveContact =>
      _prefs.getBool(LocalStorageKeys.userSaveContact) ?? false;

  bool get userViewPhoneNumber =>
      _prefs.getBool(LocalStorageKeys.userViewPhoneNumber) ?? false;

  String get userExpireDate =>
      _prefs.getString(LocalStorageKeys.userExpireDate) ?? '';

  String get documentId => _prefs.getString(LocalStorageKeys.documentId) ?? '';

  bool get isLoggedIn => _prefs.getBool(LocalStorageKeys.isLoggedIn) ?? false;

  /// تاریخ ساخت پروفایل به‌صورت ISO (از ستون created_at پروفایل).
  String get userCreatedAt =>
      _prefs.getString(LocalStorageKeys.userCreatedAt) ?? '';

  /// ذخیرهٔ تاریخ ساخت پروفایل.
  Future<void> setUserCreatedAt(String? iso) async {
    if (iso == null || iso.isEmpty) {
      await _prefs.remove(LocalStorageKeys.userCreatedAt);
      return;
    }
    await _prefs.setString(LocalStorageKeys.userCreatedAt, iso);
  }

  /// پروفایل کاربر جاری به‌صورت [UserModel].
  UserModel get currentUser => UserModel(
    id: userId,
    userId: userId,
    fullname: userFullName,
    brandName: userBrandName,
    bio: userBio,
    pathUrl: userPathUrl,
    phone: userPhone,
    logoUrl: userLogoUrl,
    domainUrl: userDomainUrl,
    expireDate: userExpireDate,
    visit: userVisit,
    changeLogoColor: userChangeLogoColor,
    saveContact: userSaveContact,
    viewPhoneNumber: userViewPhoneNumber,
    pageType: userPageType,
    fonts: userFont,
    apikeyPanel: '',
  );
}
