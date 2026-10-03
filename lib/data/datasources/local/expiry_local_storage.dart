import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../utils/date_utils.dart';
import '../../../utils/expiry_utils.dart' as expiry_utils;
import 'user_local_storage.dart';

/// ⏰ دیتاسورسِ محلیِ اعتبارِ حساب.
///
/// مسئولیت: محاسبهٔ وضعیت اعتبار حساب کاربری بر اساس `expire_date`
/// و `created_at` ذخیره‌شده در [UserLocalStorage]. از `julianDayNumber`
/// تقویم جلالی استفاده می‌کند تا تفاضلِ روزهای تقویمیِ خالص به‌دست
/// آید (بدون ساعت/دقیقه):
/// - امروز = ۱۴۰۵/۰۶/۲۹ و انقضا = ۱۴۰۵/۰۶/۲۹ → ۰ روز (فقط امروز اعتبار دارد)
/// - انقضا = ۱۴۰۵/۰۶/۳۰ → ۱ روز
/// - انقضا = ۱۴۰۵/۰۶/۳۱ → ۲ روز
///
/// consumers: گاردِ حسابِ منقضی، داشبورد (نوار اعتبار) و
/// `LocalDataSourceImpl`.
@LazySingleton()
class ExpiryLocalStorage {
  const ExpiryLocalStorage(this._userStorage);

  final UserLocalStorage _userStorage;

  /// تاریخ انقضای اشتراک (رشتهٔ شمسی مثل `1405-12-20`).
  String get expireDate => _userStorage.userExpireDate;

  /// تاریخ ساخت پروفایل به‌صورت ISO.
  DateTime? get userCreatedAt => parseDate(_userStorage.userCreatedAt);

  /// ذخیرهٔ تاریخ ساخت پروفایل.
  Future<void> setUserCreatedAt(String? iso) =>
      _userStorage.setUserCreatedAt(iso);

  /// محاسبهٔ وضعیت اعتبار حساب با تقویم جلالی.
  expiry_utils.ExpiryStatus? computeExpiry() => expiry_utils.computeExpiry(
    expireDate: expireDate,
    createdAt: userCreatedAt,
  );

  /// روزهای باقی‌مانده تا انقضا (در صورت نامعتبری null).
  int? get remainingDays => computeExpiry()?.daysLeft;

  /// آیا حساب کاربری منقضی شده است؟
  bool get isExpired => computeExpiry()?.expired ?? false;

  /// درصد طی‌شده از زمان ساخت پروفایل تا انقضا (۰..۱).
  double get expiryProgress => computeExpiry()?.progress ?? 0;

  /// رنگ وضعیت اعتبار: قرمز (منقضی) → نارنجی (≤۷ روز) → کهربایی (≤۳۰) → سبز.
  Color get expireColor {
    final days = remainingDays;
    if (days == null) return Colors.grey;
    if (days < 0) return Colors.red;
    if (days <= 7) return Colors.orange;
    if (days <= 30) return Colors.amber;
    return Colors.green;
  }

  /// پیام متنیِ وضعیت اعتبار حساب.
  String get expireStatusText {
    final days = remainingDays;
    if (expireDate.isEmpty) return '⚠️ تاریخ انقضا ثبت نشده';
    if (days == null) return '⚠️ تاریخ انقضا نامعتبر است';
    if (days < 0) return '❌ منقضی شده (${days.abs()} روز گذشته)';
    if (days == 0) return '⚠️ امروز منقضی می‌شود';
    if (days <= 7) return '⚠️ $days روز تا انقضا (نزدیک به اتمام)';
    if (days <= 30) return '🟡 $days روز تا انقضا';
    return '✅ $days روز تا انقضا';
  }

  /// تاریخ شمسیِ انقضا را به‌صورت `۱۴۰۵/۰۶/۲۹` برمی‌گرداند.
  String get expireDateFormatted {
    if (expireDate.isEmpty) return 'ثبت نشده';
    final j = parseJalaliDate(expireDate);
    if (j == null) return expireDate;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${j.year}/${two(j.month)}/${two(j.day)}';
  }
}
