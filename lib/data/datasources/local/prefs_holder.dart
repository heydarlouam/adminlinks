import 'package:shared_preferences/shared_preferences.dart';

/// 🔑 نگه‌دارندهٔ نمونهٔ [SharedPreferences] پیش از راه‌اندازی get_it.
///
/// `main.dart` ابتدا `SharedPreferences.getInstance()` را صدا می‌زند و سپس
/// `configureDependencies()` را اجرا می‌کند. بنابراین کلاس‌های دیتاسورسِ
/// محلی برای دسترسیِ همگام به prefs در این مرحلهٔ اولیه نمی‌توانند فقط
/// به get_it تکیه کنند. این کلاس آن نمونه را به‌صورت استاتیک نگه
/// می‌دارد تا همهٔ دیتاسورس‌های محلی از آن استفاده کنند.
class PrefsHolder {
  PrefsHolder._();

  static SharedPreferences? _prefs;

  /// مقداردهیِ نمونهٔ SharedPreferences.
  ///
  /// باید پیش از هر استفاده‌ای از دیتاسورس‌های محلی صدا زده شود
  /// (در `main.dart` قبل از `configureDependencies()`).
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// نمونهٔ آمادهٔ SharedPreferences.
  ///
  /// اگر `init()` هنوز صدا زده نشده باشد خطا می‌دهد.
  static SharedPreferences get instance {
    if (_prefs == null) {
      throw Exception(
        'PrefsHolder not initialized. Call PrefsHolder.init() first.',
      );
    }
    return _prefs!;
  }
}

/// 🗝 تمام کلیدهای ذخیره‌شده در حافظهٔ محلی (SharedPreferences).
///
/// تنها جایی که این کلیدها تعریف می‌شوند همین فایل است؛ همهٔ
/// دیتاسورس‌های محلی از همینجا می‌خوانند تا کلید تکراری تعریف نشود.
class LocalStorageKeys {
  LocalStorageKeys._();

  // اطلاعات کاربر
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String userFullName = 'user_full_name';
  static const String userBrandName = 'user_brand_name';
  static const String userPhone = 'user_phone';
  static const String userPathUrl = 'user_path_url';
  static const String userLogoUrl = 'user_logo_url';
  static const String userBio = 'user_bio';
  static const String userDomainUrl = 'user_domain_url';
  static const String userFont = 'user_font';
  static const String userPageType = 'user_page_type';
  static const String userVisit = 'user_visit';
  static const String userChangeLogoColor = 'user_change_logo_color';
  static const String userSaveContact = 'user_save_contact';
  static const String userViewPhoneNumber = 'user_view_phone_number';
  static const String userExpireDate = 'user_expire_date';
  static const String isLoggedIn = 'is_logged_in';
  static const String documentId = 'document_id';
  static const String userCreatedAt = 'user_created_at';

  // نقش و کلید پنل
  static const String apiKeyPanel = 'apikey_panel';
  static const String userRole = 'user_role';

  // تنظیمات فضای ابری Arvan
  static const String arvanAccessKey = 'arvan_access_key';
  static const String arvanSecretKey = 'arvan_secret_key';
  static const String arvanBucket = 'arvan_bucket';
  static const String arvanRegion = 'arvan_region';
  static const String arvanEndpoint = 'arvan_endpoint';
  static const String arvanPublicBaseUrl = 'arvan_public_base_url';
  static const String arvanProfileId = 'arvan_profile_id';
  static const String arvanApiKeyPanel = 'arvan_api_key_panel';
}
