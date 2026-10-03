// ---------------------------------------------------------------------------
// این فایل منسوخ شده است.
// مسئولیت‌های کلاس `SharedPrefManager` به کلاس‌های زیر منتقل شده‌اند و
// از این به بعد باید از طریق `getIt` از آن‌ها استفاده کنید:
//   - PrefsHolder / LocalStorageKeys → lib/data/datasources/local/prefs_holder.dart
//   - UserLocalStorage               → lib/data/datasources/local/user_local_storage.dart
//   - RoleLocalStorage               → lib/data/datasources/local/role_local_storage.dart
//   - AccessLocalStorage             → lib/data/datasources/local/access_local_storage.dart
//   - ArvanLocalStorage              → lib/data/datasources/local/arvan_local_storage.dart
//   - ExpiryLocalStorage             → lib/data/datasources/local/expiry_local_storage.dart
// کدهای این فایل بهصورت کامنت‌شده نگه داشته شده‌اند و نباید استفاده شوند.
// ---------------------------------------------------------------------------

// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
//
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../utils/date_utils.dart';
// import '../../utils/expiry_utils.dart' as expiry_utils;
//
// class SharedPrefManager {
//   static SharedPreferences? _prefs;
//
//   // ============================================================
//   // مقداردهی اولیه
//   // ============================================================
//   static Future<void> init() async {
//     _prefs = await SharedPreferences.getInstance();
//   }
//
//   static SharedPreferences get instance {
//     if (_prefs == null) {
//       throw Exception('SharedPrefManager not initialized. Call init() first.');
//     }
//     return _prefs!;
//   }
//
//   // ============================================================
//   // کلیدها
//   // ============================================================
//   static const String keyUserId = 'user_id';
//   static const String keyUserEmail = 'user_email';
//   static const String keyUserFullName = 'user_full_name';
//   static const String keyUserBrandName = 'user_brand_name';
//   static const String keyUserPhone = 'user_phone';
//   static const String keyUserPathUrl = 'user_path_url';
//   static const String keyUserLogoUrl = 'user_logo_url';
//   static const String keyUserBio = 'user_bio';
//   static const String keyUserDomainUrl = 'user_domain_url';
//   static const String keyUserFont = 'user_font';
//   static const String keyUserPageType = 'user_page_type';
//   static const String keyUserVisit = 'user_visit';
//   static const String keyUserChangeLogoColor = 'user_change_logo_color';
//   static const String keyUserSaveContact = 'user_save_contact';
//   static const String keyUserViewPhoneNumber = 'user_view_phone_number';
//   static const String keyUserExpireDate = 'user_expire_date';
//   static const String keyIsLoggedIn = 'is_logged_in';
//   static const String keyDocumentId = 'document_id';
//   static const String keyApiKeyPanel = 'apikey_panel'; // 🆕 کلید پنل کاربر
//   static const String keyUserRole = 'user_role'; // 🆕 نقش کاربر (admin/user)
//
//   // کلیدهای Arvan
//   static const String keyArvanAccessKey = 'arvan_access_key';
//   static const String keyArvanSecretKey = 'arvan_secret_key';
//   static const String keyArvanBucket = 'arvan_bucket';
//   static const String keyArvanRegion = 'arvan_region';
//   static const String keyArvanEndpoint = 'arvan_endpoint';
//   static const String keyArvanPublicBaseUrl = 'arvan_public_base_url';
//   static const String keyArvanProfileId = 'arvan_profile_id';
//
//   // در بخش کلیدها اضافه کنید:
//   static const String keyArvanApiKeyPanel = 'arvan_api_key_panel';
//
//   // در بخش Getters Arvan اضافه کنید:
//   static String get arvanApiKeyPanel =>
//       instance.getString(keyArvanApiKeyPanel) ?? '';
//
//   // ============================================================
//   // ذخیره اطلاعات کاربر
//   // ============================================================
//   static Future<void> saveUserSession({
//     required String userId,
//     required String email,
//     required String fullName,
//     required String phone,
//     required String pathUrl,
//     required String documentId,
//     String brandName = '',
//     String logoUrl = '',
//     String bio = '',
//     String domainUrl = '',
//     String font = 'vazir',
//     List<String> pageType = const [],
//     int visit = 0,
//     bool changeLogoColor = false,
//     bool saveContact = false,
//     bool viewPhoneNumber = false,
//     String expireDate = '',
//     String createdAt = '',
//   }) async {
//     final prefs = instance;
//     await prefs.setString(keyUserId, userId);
//     await prefs.setString(keyUserEmail, email);
//     await prefs.setString(keyUserFullName, fullName);
//     await prefs.setString(keyUserBrandName, brandName);
//     await prefs.setString(keyUserPhone, phone);
//     await prefs.setString(keyUserPathUrl, pathUrl);
//     await prefs.setString(keyUserLogoUrl, logoUrl);
//     await prefs.setString(keyUserBio, bio);
//     await prefs.setString(keyUserDomainUrl, domainUrl);
//     await prefs.setString(keyUserFont, font);
//     await prefs.setStringList(keyUserPageType, pageType);
//     await prefs.setInt(keyUserVisit, visit);
//     await prefs.setBool(keyUserChangeLogoColor, changeLogoColor);
//     await prefs.setBool(keyUserSaveContact, saveContact);
//     await prefs.setBool(keyUserViewPhoneNumber, viewPhoneNumber);
//     await prefs.setString(keyUserExpireDate, expireDate);
//     await setUserCreatedAt(createdAt);
//     await prefs.setString(keyDocumentId, documentId);
//     await prefs.setBool(keyIsLoggedIn, true);
//   }
//
//   // ============================================================
//   // پاک کردن تمام اطلاعات (خروج از حساب)
//   // ============================================================
//   static Future<void> clearAll() async {
//     await instance.clear(); // پاک کردن یکباره همه چیز
//   }
//
//   // ============================================================
//   // Getters
//   // ============================================================
//   static String get userId => instance.getString(keyUserId) ?? '';
//
//   static String get userEmail => instance.getString(keyUserEmail) ?? '';
//
//   static String get userFullName => instance.getString(keyUserFullName) ?? '';
//
//   static String get userBrandName => instance.getString(keyUserBrandName) ?? '';
//
//   static String get userPhone => instance.getString(keyUserPhone) ?? '';
//
//   static String get userPathUrl => instance.getString(keyUserPathUrl) ?? '';
//
//   static String get userLogoUrl => instance.getString(keyUserLogoUrl) ?? '';
//
//   static String get userBio => instance.getString(keyUserBio) ?? '';
//
//   static String get userDomainUrl => instance.getString(keyUserDomainUrl) ?? '';
//
//   static String get userFont => instance.getString(keyUserFont) ?? 'vazir';
//
//   static List<String> get userPageType =>
//       instance.getStringList(keyUserPageType) ?? [];
//
//   // ============================================================
//   // 🛡 کنترل دسترسی بر اساس page_type
//   // ============================================================
//   /// آیا کاربر این نوع صفحه را دارد؟
//   static bool hasPageType(String type) => userPageType.contains(type);
//
//   /// دسترسی به بخش پروفایل
//   static bool get canAccessProfile => hasPageType('profile');
//
//   /// دسترسی به بخش منوها
//   static bool get canAccessMenu => hasPageType('menu');
//
//   /// دسترسی به بخش نمونه کارها
//   static bool get canAccessPortfolio => hasPageType('portfolio');
//
//   /// دسترسی به بخش ساعات کاری و نوبت‌دهی
//   static bool get canAccessReserve => hasPageType('reserve');
//
//   /// دسترسی به بخش بنرها
//   static bool get canAccessBanner => hasPageType('banner');
//
//   /// دسترسی به بخش مجوزها
//   static bool get canAccessLicense => hasPageType('license');
//
//   /// دسترسی به لینک‌های اختصاصی
//   static bool get canAccessDedicatedLink => hasPageType('dedicatedlink');
//
//   /// دسترسی به ثبت/ویرایش لینک‌ها
//   static bool get canAccessLink => hasPageType('link');
//
//   /// دسترسی به ثبت/ویرایش آدرس‌ها
//   static bool get canAccessAddress => hasPageType('address');
//
//   /// دسترسی به ثبت/ویرایش کارت‌های بانکی
//   static bool get canAccessCardNumber => hasPageType('cardnumber');
//
//   static int get userVisit => instance.getInt(keyUserVisit) ?? 0;
//
//   static bool get userChangeLogoColor =>
//       instance.getBool(keyUserChangeLogoColor) ?? false;
//
//   static bool get userSaveContact =>
//       instance.getBool(keyUserSaveContact) ?? false;
//
//   static bool get userViewPhoneNumber =>
//       instance.getBool(keyUserViewPhoneNumber) ?? false;
//
//   static String get userExpireDate =>
//       instance.getString(keyUserExpireDate) ?? '';
//
//   static String get apiKeyPanel => instance.getString(keyApiKeyPanel) ?? '';
//
//   // ============================================================
//   // 🧑‍💼 نقش کاربر (admin / user)
//   // ============================================================
//   static String get userRole => instance.getString(keyUserRole) ?? 'user';
//
//   static bool get isAdmin => userRole == 'admin';
//
//   static Future<void> setUserRole(String role) async =>
//       await instance.setString(keyUserRole, role);
//
//   static Future<void> setApiKeyPanel(String value) async =>
//       await instance.setString(keyApiKeyPanel, value);
//
//   static String get documentId => instance.getString(keyDocumentId) ?? '';
//
//   static bool get isLoggedIn => instance.getBool(keyIsLoggedIn) ?? false;
//
//   // ============================================================
//   // Getters Arvan
//   // ============================================================
//   static String get arvanAccessKey =>
//       instance.getString(keyArvanAccessKey) ?? '';
//
//   static String get arvanSecretKey =>
//       instance.getString(keyArvanSecretKey) ?? '';
//
//   static String get arvanBucket => instance.getString(keyArvanBucket) ?? '';
//
//   static String get arvanRegion => instance.getString(keyArvanRegion) ?? '';
//
//   static String get arvanEndpoint => instance.getString(keyArvanEndpoint) ?? '';
//
//   static String get arvanPublicBaseUrl =>
//       instance.getString(keyArvanPublicBaseUrl) ?? '';
//
//   static String get arvanProfileId =>
//       instance.getString(keyArvanProfileId) ?? '';
//
//   // ============================================================
//   // Setters Arvan
//   // ============================================================
//   static Future<void> saveArvanConfig({
//     required String accessKey,
//     required String secretKey,
//     required String bucket,
//     required String region,
//     required String endpoint,
//     required String publicBaseUrl,
//     required String profileId,
//     String apiKeyPanel = '', // 🆕 اضافه شد
//   }) async {
//     final prefs = instance;
//     await prefs.setString(keyArvanAccessKey, accessKey);
//     await prefs.setString(keyArvanSecretKey, secretKey);
//     await prefs.setString(keyArvanBucket, bucket);
//     await prefs.setString(keyArvanRegion, region);
//     await prefs.setString(keyArvanEndpoint, endpoint);
//     await prefs.setString(keyArvanPublicBaseUrl, publicBaseUrl);
//     await prefs.setString(keyArvanProfileId, profileId);
//     await prefs.setString(keyArvanApiKeyPanel, apiKeyPanel); // 🆕 اضافه شد
//   }
//
//   static Future<void> clearArvanConfig() async {
//     final prefs = instance;
//     await prefs.remove(keyArvanAccessKey);
//     await prefs.remove(keyArvanSecretKey);
//     await prefs.remove(keyArvanBucket);
//     await prefs.remove(keyArvanRegion);
//     await prefs.remove(keyArvanEndpoint);
//     await prefs.remove(keyArvanPublicBaseUrl);
//     await prefs.remove(keyArvanProfileId);
//     await prefs.remove(keyArvanApiKeyPanel); // 🆕 اضافه شد
//   }
//
//   // ============================================================
//   // ⏰ اعتبار حساب بر اساس julianDayNumber شمسی
//   // ============================================================
//   /// کلید ذخیرهٔ تاریخ ساخت پروفایل (برای محاسبهٔ درصد پیشرفت اعتبار).
//   static const String keyUserCreatedAt = 'user_created_at';
//
//   /// تاریخ ساخت پروفایل به‌صورت ISO (از ستون created_at پروفایل).
//   static DateTime? get userCreatedAt =>
//       parseDate(instance.getString(keyUserCreatedAt));
//
//   /// ذخیرهٔ تاریخ ساخت پروفایل.
//   static Future<void> setUserCreatedAt(String? iso) async {
//     if (iso == null || iso.isEmpty) {
//       await instance.remove(keyUserCreatedAt);
//       return;
//     }
//     await instance.setString(keyUserCreatedAt, iso);
//   }
//
//   /// محاسبهٔ وضعیت اعتبار حساب با تقویم جلالی.
//   ///
//   /// از `julianDayNumber` استفاده می‌کند تا تفاضلِ روزهای تقویمیِ خالص
//   /// به‌دست آید (بدون ساعت/دقیقه):
//   /// - امروز = ۱۴۰۵/۰۶/۲۹ و انقضا = ۱۴۰۵/۰۶/۲۹ → ۰ روز (فقط امروز اعتبار دارد)
//   /// - انقضا = ۱۴۰۵/۰۶/۳۰ → ۱ روز
//   /// - انقضا = ۱۴۰۵/۰۶/۳۱ → ۲ روز
//   static expiry_utils.ExpiryStatus? computeExpiry() => expiry_utils
//       .computeExpiry(expireDate: userExpireDate, createdAt: userCreatedAt);
//
//   /// روزهای باقی‌مانده تا انقضا (در صورت نامعتبری null).
//   static int? get remainingDays => computeExpiry()?.daysLeft;
//
//   /// آیا حساب کاربری منقضی شده است؟
//   static bool get isExpired => computeExpiry()?.expired ?? false;
//
//   /// درصد طی‌شده از زمان ساخت پروفایل تا انقضا (۰..۱).
//   static double get expiryProgress => computeExpiry()?.progress ?? 0;
//
//   /// رنگ وضعیت اعتبار: قرمز (منقضی) → نارنجی (≤۷ روز) → کهربایی (≤۳۰) → سبز.
//   static Color get expireColor {
//     final days = remainingDays;
//     if (days == null) return Colors.grey;
//     if (days < 0) return Colors.red;
//     if (days <= 7) return Colors.orange;
//     if (days <= 30) return Colors.amber;
//     return Colors.green;
//   }
//
//   /// پیام متنیِ وضعیت اعتبار حساب.
//   static String get expireStatusText {
//     final days = remainingDays;
//     if (userExpireDate.isEmpty) return '⚠️ تاریخ انقضا ثبت نشده';
//     if (days == null) return '⚠️ تاریخ انقضا نامعتبر است';
//     if (days < 0) return '❌ منقضی شده (${days.abs()} روز گذشته)';
//     if (days == 0) return '⚠️ امروز منقضی می‌شود';
//     if (days <= 7) return '⚠️ $days روز تا انقضا (نزدیک به اتمام)';
//     if (days <= 30) return '🟡 $days روز تا انقضا';
//     return '✅ $days روز تا انقضا';
//   }
//
//   /// تاریخ شمسیِ انقضا را به‌صورت `۱۴۰۵/۰۶/۲۹` برمی‌گرداند.
//   static String get expireDateFormatted {
//     if (userExpireDate.isEmpty) return 'ثبت نشده';
//     final j = parseJalaliDate(userExpireDate);
//     if (j == null) return userExpireDate;
//     String two(int n) => n.toString().padLeft(2, '0');
//     return '${j.year}/${two(j.month)}/${two(j.day)}';
//   }
// }
//
