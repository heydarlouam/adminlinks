import 'package:shamsi_date/shamsi_date.dart';

import '../utils/date_utils.dart';

/// نتیجهٔ محاسبهٔ وضعیت انقضای پروفایل.
class ExpiryStatus {
  const ExpiryStatus({
    required this.daysLeft,
    required this.progress,
    required this.expired,
  });

  /// روزهای باقی‌مانده تا انقضا (منفی یعنی گذشته است).
  final int daysLeft;

  /// درصد طی‌شده از زمان ساخت پروفایل تا انقضا (۰..۱).
  final double progress;

  /// آیا پروفایل منقضی شده است؟
  final bool expired;
}

/// محاسبهٔ روزهای باقی‌مانده تا انقضای پروفایل.
///
/// `expire_date` سرور رشته‌ای شمسی مثل `"1405-12-20"` است؛
/// با زمان حال مقایسه می‌شود تا مشخص شود گذشته است یا نه.
///
/// از `julianDayNumber` استفاده می‌کنیم تا تفاضلِ روزهای تقویمیِ خالص
/// به‌دست آید (بدون در نظر گرفتن ساعت/دقیقه). در نتیجه:
/// - امروز = ۱۴۰۵/۰۶/۲۹ و انقضا = ۱۴۰۵/۰۶/۲۹ → ۰ روز (فقط امروز اعتبار دارد)
/// - انقضا = ۱۴۰۵/۰۶/۳۰ → ۱ روز
/// - انقضا = ۱۴۰۵/۰۶/۳۱ → ۲ روز
ExpiryStatus? computeExpiry({
  required String? expireDate,
  required DateTime? createdAt,
}) {
  if (expireDate == null || expireDate.isEmpty) return null;

  final expiryJalali = parseJalaliDate(expireDate);
  if (expiryJalali == null) return null;

  // امروز را به شمسی می‌بریم و روزهای تقویمی را می‌شماریم.
  final nowJalali = Jalali.now();
  final daysLeft = expiryJalali.julianDayNumber - nowJalali.julianDayNumber;

  // درصد طی‌شده: از روزِ ساخت پروفایل تا روزِ انقضا.
  double progress = 0;
  if (createdAt != null) {
    final createdJalali = Jalali.fromDateTime(createdAt);
    final totalDays =
        expiryJalali.julianDayNumber - createdJalali.julianDayNumber;
    if (totalDays > 0) {
      progress =
          (nowJalali.julianDayNumber - createdJalali.julianDayNumber) /
          totalDays;
      progress = progress.clamp(0.0, 1.0);
    }
  }

  return ExpiryStatus(
    daysLeft: daysLeft,
    progress: progress,
    expired: daysLeft < 0,
  );
}
