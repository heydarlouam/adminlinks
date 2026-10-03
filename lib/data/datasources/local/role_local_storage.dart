import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'prefs_holder.dart';

/// 🧑‍💼 دیتاسورسِ محلیِ نقشِ کاربر.
///
/// مسئولیت: نگه‌داشتن نقش کاربر (`admin`/`user`) و `apikey_panel` مرتبط
/// با پنل او. این دو مقدار تعیین می‌کنند چه بخش‌هایی از پنل ادمین
/// نمایش داده می‌شود.
///
/// consumers: صفحهٔ ورود (نوشتن نقش پس از لاگین)، داشبورد و دراور
/// (بررسی `isAdmin`) و `LocalDataSourceImpl`.
@LazySingleton()
class RoleLocalStorage {
  const RoleLocalStorage();

  SharedPreferences get _prefs => PrefsHolder.instance;

  /// نقش کاربر (پیش‌فرض: `user`).
  String get userRole => _prefs.getString(LocalStorageKeys.userRole) ?? 'user';

  /// آیا کاربر ادمین است؟
  bool get isAdmin => userRole == 'admin';

  /// ذخیرهٔ نقش کاربر.
  Future<void> setUserRole(String role) async =>
      await _prefs.setString(LocalStorageKeys.userRole, role);

  /// `apikey_panel` کاربر.
  String get apiKeyPanel =>
      _prefs.getString(LocalStorageKeys.apiKeyPanel) ?? '';

  /// ذخیرهٔ `apikey_panel` کاربر.
  Future<void> setApiKeyPanel(String value) async =>
      await _prefs.setString(LocalStorageKeys.apiKeyPanel, value);
}
