import 'package:adminlinks/utils/date_utils.dart';
import 'package:adminlinks/utils/expiry_utils.dart' as expiry_utils;

/// 🧮 محاسبهٔ وضعیت اعتبارِ یک کاربر، بر اساس رکوردِ جدول `profiles`.
///
/// `expire_date` در دیتابیس رشته‌ای شمسی مثل `"1405-12-20"` است و
/// `created_at` یک تاریخ میلادی ISO است؛ هر دو به کمک ابزارهای
/// `expiry_utils` و `date_utils` پردازش می‌شوند.
class UserExpiry {
  const UserExpiry({
    this.daysLeft,
    required this.expired,
    required this.text,
    required this.createdText,
  });

  /// روزهای باقی‌مانده تا انقضا (null یعنی تاریخ انقضا ثبت/معتبر نیست).
  final int? daysLeft;

  /// آیا حساب منقضی شده است؟
  final bool expired;

  /// تاریخ شمسیِ انقضا (یا پیامِ «ثبت نشده»).
  final String text;

  /// تاریخ شمسیِ ساخت حساب.
  final String createdText;

  static UserExpiry fromUser(Map<String, dynamic> user) {
    final expireDate = user['expire_date']?.toString();
    final createdRaw = user['created_at']?.toString();

    final created = parseDate(createdRaw);

    final status = expiry_utils.computeExpiry(
      expireDate: expireDate,
      createdAt: created,
    );

    final daysLeft = status?.daysLeft;
    final expired = status?.expired ?? false;

    String text;
    if (expireDate == null || expireDate.trim().isEmpty) {
      text = 'ثبت نشده';
    } else {
      final j = parseJalaliDate(expireDate);
      if (j == null) {
        text = expireDate;
      } else {
        String two(int n) => n.toString().padLeft(2, '0');
        text = '${j.year}/${two(j.month)}/${two(j.day)}';
      }
    }

    return UserExpiry(
      daysLeft: daysLeft,
      expired: expired,
      text: text,
      createdText: formatJalali(created),
    );
  }
}

/// آیا حسابِ این کاربر منقضی شده است؟
bool isUserExpired(Map<String, dynamic> user) =>
    UserExpiry.fromUser(user).expired;

/// روزهای باقی‌مانده تا انقضای این کاربر (null یعنی تاریخ معتبر نیست).
int? userExpiryDays(Map<String, dynamic> user) =>
    UserExpiry.fromUser(user).daysLeft;

/// تاریخ شمسیِ انقضای این کاربر (یا «ثبت نشده»).
String userExpiryText(Map<String, dynamic> user) =>
    UserExpiry.fromUser(user).text;

/// تاریخ شمسیِ ساختِ حسابِ این کاربر.
String userCreatedText(Map<String, dynamic> user) =>
    UserExpiry.fromUser(user).createdText;
