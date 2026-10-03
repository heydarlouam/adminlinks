import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/arvan_config_model.dart';
import 'prefs_holder.dart';

/// ☁️ دیتاسورسِ محلیِ تنظیماتِ فضای ابری Arvan.
///
/// مسئولیت: خواندن/نوشتن پیکربندیِ S3-style که از Edge Function
/// `get-profile-bucket` گرفته شده است. تمام بخش‌هایی که آپلود عکس
/// دارند (منو / نمونه‌کار / بنر / گواهی / پروفایل) از این مقادیر
/// استفاده می‌کنند.
///
/// consumers: آپلودر Arvan، `pick_file`، صفحهٔ بنرها، صفحهٔ گواهی‌ها،
/// صفحهٔ لینک‌ها و `LocalDataSourceImpl`.
@LazySingleton()
class ArvanLocalStorage {
  const ArvanLocalStorage();

  SharedPreferences get _prefs => PrefsHolder.instance;

  // ============================================================
  // Getters
  // ============================================================

  String get arvanAccessKey =>
      _prefs.getString(LocalStorageKeys.arvanAccessKey) ?? '';

  String get arvanSecretKey =>
      _prefs.getString(LocalStorageKeys.arvanSecretKey) ?? '';

  String get arvanBucket =>
      _prefs.getString(LocalStorageKeys.arvanBucket) ?? '';

  String get arvanRegion =>
      _prefs.getString(LocalStorageKeys.arvanRegion) ?? '';

  String get arvanEndpoint =>
      _prefs.getString(LocalStorageKeys.arvanEndpoint) ?? '';

  String get arvanPublicBaseUrl =>
      _prefs.getString(LocalStorageKeys.arvanPublicBaseUrl) ?? '';

  String get arvanProfileId =>
      _prefs.getString(LocalStorageKeys.arvanProfileId) ?? '';

  String get arvanApiKeyPanel =>
      _prefs.getString(LocalStorageKeys.arvanApiKeyPanel) ?? '';

  /// آیا تمام مقادیر لازمِ Arvan موجود است؟
  bool get hasConfig =>
      arvanAccessKey.isNotEmpty &&
      arvanSecretKey.isNotEmpty &&
      arvanBucket.isNotEmpty &&
      arvanRegion.isNotEmpty &&
      arvanEndpoint.isNotEmpty;

  /// تنظیمات Arvan به‌صورت [ArvanConfigModel].
  ArvanConfigModel get arvanConfig => ArvanConfigModel(
    accessKey: arvanAccessKey,
    secretKey: arvanSecretKey,
    bucket: arvanBucket,
    region: arvanRegion,
    endpoint: arvanEndpoint,
    publicBaseUrl: arvanPublicBaseUrl,
    profileId: arvanProfileId,
    apiKeyPanel: arvanApiKeyPanel,
  );

  // ============================================================
  // Setters
  // ============================================================

  /// ذخیرهٔ کامل تنظیمات Arvan.
  Future<void> saveArvanConfig({
    required String accessKey,
    required String secretKey,
    required String bucket,
    required String region,
    required String endpoint,
    required String publicBaseUrl,
    required String profileId,
    String apiKeyPanel = '',
  }) async {
    final prefs = _prefs;
    await prefs.setString(LocalStorageKeys.arvanAccessKey, accessKey);
    await prefs.setString(LocalStorageKeys.arvanSecretKey, secretKey);
    await prefs.setString(LocalStorageKeys.arvanBucket, bucket);
    await prefs.setString(LocalStorageKeys.arvanRegion, region);
    await prefs.setString(LocalStorageKeys.arvanEndpoint, endpoint);
    await prefs.setString(LocalStorageKeys.arvanPublicBaseUrl, publicBaseUrl);
    await prefs.setString(LocalStorageKeys.arvanProfileId, profileId);
    await prefs.setString(LocalStorageKeys.arvanApiKeyPanel, apiKeyPanel);
  }

  /// پاک کردن تنظیمات Arvan.
  Future<void> clearArvanConfig() async {
    final prefs = _prefs;
    await prefs.remove(LocalStorageKeys.arvanAccessKey);
    await prefs.remove(LocalStorageKeys.arvanSecretKey);
    await prefs.remove(LocalStorageKeys.arvanBucket);
    await prefs.remove(LocalStorageKeys.arvanRegion);
    await prefs.remove(LocalStorageKeys.arvanEndpoint);
    await prefs.remove(LocalStorageKeys.arvanPublicBaseUrl);
    await prefs.remove(LocalStorageKeys.arvanProfileId);
    await prefs.remove(LocalStorageKeys.arvanApiKeyPanel);
  }
}
