import 'package:injectable/injectable.dart';

import 'user_local_storage.dart';

/// 🛡 دیتاسورسِ محلیِ کنترلِ دسترسی بر اساس `page_type`.
///
/// مسئولیت: نگه‌داشتن لیست نوع صفحه‌هایی که کاربر خریداری کرده و
/// پاسخ به سؤال «آیا کاربر به بخش X دسترسی دارد؟». این لیست در
/// [UserLocalStorage] ذخیره می‌شود و این کلاس فقط منطقِ دسترسی را
/// روی آن می‌سازد.
///
/// consumers: دراور (نمایش/مخفی کردن آیتم‌های منو)، صفحهٔ لینک‌ها،
/// صفحهٔ کارت‌های بانکی، صفحهٔ مدیریت کاربران و `LocalDataSourceImpl`.
@LazySingleton()
class AccessLocalStorage {
  const AccessLocalStorage(this._userStorage);

  final UserLocalStorage _userStorage;

  /// لیست نوع صفحه‌های خریداری‌شده توسط کاربر.
  List<String> get userPageType => _userStorage.userPageType;

  /// آیا کاربر این نوع صفحه را دارد؟
  bool hasPageType(String type) => userPageType.contains(type);

  /// دسترسی به بخش پروفایل
  bool get canAccessProfile => hasPageType('profile');

  /// دسترسی به بخش منوها
  bool get canAccessMenu => hasPageType('menu');

  /// دسترسی به بخش نمونه کارها
  bool get canAccessPortfolio => hasPageType('portfolio');

  /// دسترسی به بخش ساعات کاری و نوبت‌دهی
  bool get canAccessReserve => hasPageType('reserve');

  /// دسترسی به بخش بنرها
  bool get canAccessBanner => hasPageType('banner');

  /// دسترسی به بخش مجوزها
  bool get canAccessLicense => hasPageType('license');

  /// دسترسی به لینک‌های اختصاصی
  bool get canAccessDedicatedLink => hasPageType('dedicatedlink');

  /// دسترسی به ثبت/ویرایش لینک‌ها
  bool get canAccessLink => hasPageType('link');

  /// دسترسی به ثبت/ویرایش آدرس‌ها
  bool get canAccessAddress => hasPageType('address');

  /// دسترسی به ثبت/ویرایش کارت‌های بانکی
  bool get canAccessCardNumber => hasPageType('cardnumber');
}
