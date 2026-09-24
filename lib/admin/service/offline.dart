import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:shamsi_date/shamsi_date.dart';

class SharedPrefManager {
  static SharedPreferences? _prefs;

  // ============================================================
  // مقداردهی اولیه
  // ============================================================
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get instance {
    if (_prefs == null) {
      throw Exception('SharedPrefManager not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ============================================================
  // کلیدها
  // ============================================================
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserFullName = 'user_full_name';
  static const String keyUserBrandName = 'user_brand_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserPathUrl = 'user_path_url';
  static const String keyUserLogoUrl = 'user_logo_url';
  static const String keyUserBio = 'user_bio';
  static const String keyUserDomainUrl = 'user_domain_url';
  static const String keyUserFont = 'user_font';
  static const String keyUserPageType = 'user_page_type';
  static const String keyUserVisit = 'user_visit';
  static const String keyUserChangeLogoColor = 'user_change_logo_color';
  static const String keyUserSaveContact = 'user_save_contact';
  static const String keyUserViewPhoneNumber = 'user_view_phone_number';
  static const String keyUserExpireDate = 'user_expire_date';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyDocumentId = 'document_id';

  // کلیدهای Arvan
  static const String keyArvanAccessKey = 'arvan_access_key';
  static const String keyArvanSecretKey = 'arvan_secret_key';
  static const String keyArvanBucket = 'arvan_bucket';
  static const String keyArvanRegion = 'arvan_region';
  static const String keyArvanEndpoint = 'arvan_endpoint';
  static const String keyArvanPublicBaseUrl = 'arvan_public_base_url';
  static const String keyArvanProfileId = 'arvan_profile_id';

  // در بخش کلیدها اضافه کنید:
  static const String keyArvanApiKeyPanel = 'arvan_api_key_panel';

  // در بخش Getters Arvan اضافه کنید:
  static String get arvanApiKeyPanel =>
      instance.getString(keyArvanApiKeyPanel) ?? '';

  // ============================================================
  // ذخیره اطلاعات کاربر
  // ============================================================
  static Future<void> saveUserSession({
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
  }) async {
    final prefs = instance;
    await prefs.setString(keyUserId, userId);
    await prefs.setString(keyUserEmail, email);
    await prefs.setString(keyUserFullName, fullName);
    await prefs.setString(keyUserBrandName, brandName);
    await prefs.setString(keyUserPhone, phone);
    await prefs.setString(keyUserPathUrl, pathUrl);
    await prefs.setString(keyUserLogoUrl, logoUrl);
    await prefs.setString(keyUserBio, bio);
    await prefs.setString(keyUserDomainUrl, domainUrl);
    await prefs.setString(keyUserFont, font);
    await prefs.setStringList(keyUserPageType, pageType);
    await prefs.setInt(keyUserVisit, visit);
    await prefs.setBool(keyUserChangeLogoColor, changeLogoColor);
    await prefs.setBool(keyUserSaveContact, saveContact);
    await prefs.setBool(keyUserViewPhoneNumber, viewPhoneNumber);
    await prefs.setString(keyUserExpireDate, expireDate);
    await prefs.setString(keyDocumentId, documentId);
    await prefs.setBool(keyIsLoggedIn, true);
  }

  // ============================================================
  // پاک کردن تمام اطلاعات (خروج از حساب)
  // ============================================================
  static Future<void> clearAll() async {
    await instance.clear(); // پاک کردن یکباره همه چیز
  }

  // ============================================================
  // Getters
  // ============================================================
  static String get userId => instance.getString(keyUserId) ?? '';

  static String get userEmail => instance.getString(keyUserEmail) ?? '';

  static String get userFullName => instance.getString(keyUserFullName) ?? '';

  static String get userBrandName => instance.getString(keyUserBrandName) ?? '';

  static String get userPhone => instance.getString(keyUserPhone) ?? '';

  static String get userPathUrl => instance.getString(keyUserPathUrl) ?? '';

  static String get userLogoUrl => instance.getString(keyUserLogoUrl) ?? '';

  static String get userBio => instance.getString(keyUserBio) ?? '';

  static String get userDomainUrl => instance.getString(keyUserDomainUrl) ?? '';

  static String get userFont => instance.getString(keyUserFont) ?? 'vazir';

  static List<String> get userPageType =>
      instance.getStringList(keyUserPageType) ?? [];

  static int get userVisit => instance.getInt(keyUserVisit) ?? 0;

  static bool get userChangeLogoColor =>
      instance.getBool(keyUserChangeLogoColor) ?? false;

  static bool get userSaveContact =>
      instance.getBool(keyUserSaveContact) ?? false;

  static bool get userViewPhoneNumber =>
      instance.getBool(keyUserViewPhoneNumber) ?? false;

  static String get userExpireDate =>
      instance.getString(keyUserExpireDate) ?? '';

  static String get documentId => instance.getString(keyDocumentId) ?? '';

  static bool get isLoggedIn => instance.getBool(keyIsLoggedIn) ?? false;

  // ============================================================
  // Getters Arvan
  // ============================================================
  static String get arvanAccessKey =>
      instance.getString(keyArvanAccessKey) ?? '';

  static String get arvanSecretKey =>
      instance.getString(keyArvanSecretKey) ?? '';

  static String get arvanBucket => instance.getString(keyArvanBucket) ?? '';

  static String get arvanRegion => instance.getString(keyArvanRegion) ?? '';

  static String get arvanEndpoint => instance.getString(keyArvanEndpoint) ?? '';

  static String get arvanPublicBaseUrl =>
      instance.getString(keyArvanPublicBaseUrl) ?? '';

  static String get arvanProfileId =>
      instance.getString(keyArvanProfileId) ?? '';

  // ============================================================
  // Setters Arvan
  // ============================================================
  static Future<void> saveArvanConfig({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required String endpoint,
    required String publicBaseUrl,
    required String profileId,
    String apiKeyPanel = '', // 🆕 اضافه شد
  }) async {
    final prefs = instance;
    await prefs.setString(keyArvanAccessKey, accessKey);
    await prefs.setString(keyArvanSecretKey, secretKey);
    await prefs.setString(keyArvanBucket, bucket);
    await prefs.setString(keyArvanRegion, region);
    await prefs.setString(keyArvanEndpoint, endpoint);
    await prefs.setString(keyArvanPublicBaseUrl, publicBaseUrl);
    await prefs.setString(keyArvanProfileId, profileId);
    await prefs.setString(keyArvanApiKeyPanel, apiKeyPanel); // 🆕 اضافه شد
  }

  static Future<void> clearArvanConfig() async {
    final prefs = instance;
    await prefs.remove(keyArvanAccessKey);
    await prefs.remove(keyArvanSecretKey);
    await prefs.remove(keyArvanBucket);
    await prefs.remove(keyArvanRegion);
    await prefs.remove(keyArvanEndpoint);
    await prefs.remove(keyArvanPublicBaseUrl);
    await prefs.remove(keyArvanProfileId);
    await prefs.remove(keyArvanApiKeyPanel); // 🆕 اضافه شد
  }
}

class ExpireDateHelper {
  static DateTime? parseShamsiToGregorian(String shamsiDate) {
    try {
      if (shamsiDate.isEmpty) return null;
      final parts = shamsiDate.split('-');
      if (parts.length != 3) return null;
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);
      final shamsi = Jalali(year, month, day);
      final gregorian = shamsi.toDateTime();
      return DateTime(
        gregorian.year,
        gregorian.month,
        gregorian.day,
        23,
        59,
        59,
      );
    } catch (e) {
      return null;
    }
  }

  static int getRemainingDays(String shamsiDate) {
    final expireDate = parseShamsiToGregorian(shamsiDate);
    if (expireDate == null) return -1;
    final now = DateTime.now();
    final difference = expireDate.difference(now);
    return difference.inDays;
  }

  static String getExpireStatus(String shamsiDate) {
    final days = getRemainingDays(shamsiDate);
    if (shamsiDate.isEmpty) return '⚠️ تاریخ انقضا ثبت نشده';
    if (days < 0) return '❌ منقضی شده (${days.abs()} روز گذشته)';
    if (days == 0) return '⚠️ امروز منقضی می‌شود';
    if (days <= 7) return '⚠️ ${days} روز تا انقضا (نزدیک به اتمام)';
    if (days <= 30) return '🟡 ${days} روز تا انقضا';
    return '✅ ${days} روز تا انقضا';
  }

  static Color getExpireColor(String shamsiDate) {
    final days = getRemainingDays(shamsiDate);
    if (shamsiDate.isEmpty) return Colors.grey;
    if (days < 0) return Colors.red;
    if (days <= 7) return Colors.orange;
    if (days <= 30) return Colors.amber;
    return Colors.green;
  }

  static String formatShamsiDate(String shamsiDate) {
    if (shamsiDate.isEmpty) return 'ثبت نشده';
    try {
      final parts = shamsiDate.split('-');
      if (parts.length != 3) return shamsiDate;
      return '${parts[0]}/${parts[1]}/${parts[2]}';
    } catch (e) {
      return shamsiDate;
    }
  }
}
