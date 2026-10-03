import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:fluttericon/typicons_icons.dart';

import 'package:adminlinks/pages/global/open_url_stub.dart'
    if (dart.library.html) 'package:adminlinks/pages/global/open_url_web.dart';
import 'package:adminlinks/data/datasources/local/expiry_local_storage.dart';
import 'package:adminlinks/injection.dart';

/// 🚫 گاردِ یکپارچهٔ حسابِ منقضی.
///
/// وقتی حساب کاربری منقضی شده باشد، کاربر نباید بتواند چیزی اضافه یا
/// ویرایش کند. به‌جای مخفی کردن دکمه‌ها، دکمه‌ها سر جایشان می‌مانند و
/// با کلیک کردن این دیالوگ باز می‌شود تا کاربر را از وضعیت مطلع کند.
///
/// نحوهٔ استفاده در صفحات:
///
/// ```dart
/// onPressed: () {
///   if (ExpiredAccountGuard.blockIfExpired(context)) return;
///   _showCreateBottomSheet();
/// },
/// ```
class ExpiredAccountGuard {
  ExpiredAccountGuard._();

  /// آیا حساب منقضی شده است؟
  static bool get isExpired => getIt<ExpiryLocalStorage>().isExpired;

  /// روزهای گذشته از تاریخ انقضا (مثبت). صفر یعنی هنوز منقضی نشده است.
  static int get daysOverdue {
    if (!isExpired) return 0;
    final days = getIt<ExpiryLocalStorage>().remainingDays;
    return days == null ? 0 : days.abs();
  }

  /// اگر حساب منقضی شده باشد دیالوگ را نشان می‌دهد و `true` برمی‌گرداند
  /// (یعنی فراخوانیِ کنترل‌کننده باید متوقف شود). در غیر این صورت `false`.
  static bool blockIfExpired(BuildContext context) {
    if (!isExpired) return false;
    showExpiredAccountDialog(context);
    return true;
  }

  /// نمایش دیالوگ عمومیِ «حساب منقضی شده».
  ///
  /// می‌توان آن را از هر صفحه‌ای فراخواند. محتوای آن شامل مدت زمان گذشته
  /// از انقضا، تاریخ انقضا، لینکِ کنسول و شماره تماس جهت فعال‌سازی است.
  static Future<void> showExpiredAccountDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => const _ExpiredAccountDialog(),
    );
  }
}

/// دیالوگِ یکپارچهٔ حسابِ منقضی.
class _ExpiredAccountDialog extends StatelessWidget {
  const _ExpiredAccountDialog();

  static const String _consoleUrl = 'https://console.tmlinks.ir';
  static const String _supportPhone = '09013757395';
  // شمارهٔ نمایشیِ فارسی برای کاربر
  static const String _supportPhoneFa = '09013757395';

  /// تبدیل اعداد انگلیسی به فارسی برای نمایش.
  String _toFa(String input) {
    const en = '0123456789';
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    var out = input;
    for (var i = 0; i < en.length; i++) {
      out = out.replaceAll(en[i], fa[i]);
    }
    return out;
  }

  String _overdueText() {
    final days = ExpiredAccountGuard.daysOverdue;
    if (days <= 0) return 'امروز اعتبار حساب شما به پایان می‌رسد.';
    if (days == 1) return '۱ روز از پایان اعتبار حساب شما می‌گذرد.';
    if (days < 30) {
      return '${_toFa(days.toString())} روز از پایان اعتبار حساب شما می‌گذرد.';
    }
    final months = (days / 30).floor();
    final rem = days % 30;
    if (rem == 0) {
      return '${_toFa(months.toString())} ماه از پایان اعتبار حساب شما می‌گذرد.';
    }
    return '${_toFa(months.toString())} ماه و ${_toFa(rem.toString())} روز '
        'از پایان اعتبار حساب شما می‌گذرد.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🔕 آیکون
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Typicons.lock,
                  color: Colors.red.shade600,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),

              // عنوان
              Text(
                'اعتبار حساب به پایان رسیده است',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
              const SizedBox(height: 8),

              // مدت زمان گذشته
              Text(
                _overdueText(),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 6),

              // تاریخ انقضا
              Text(
                'تاریخ پایان اعتبار: ${getIt<ExpiryLocalStorage>().expireDateFormatted}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),

              // 🌐 دکمهٔ کنسول
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openConsole(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3949AB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Typicons.globe, size: 18),
                  label: const Text(
                    'ورود به کنسول tmlinks',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 📞 دکمهٔ تماس
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _callSupport(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green.shade700,
                    side: BorderSide(color: Colors.green.shade300, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Typicons.phone_outline, size: 18),
                  label: Text(
                    'تماس جهت فعال‌سازی: $_supportPhoneFa',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // دکمهٔ بستن
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('بستن'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// باز کردن کنسول در مرورگر (تب جدید).
  void _openConsole(BuildContext context) {
    // 🌐 فقط در Flutter Web تب جدید باز می‌کند (conditional import).
    openUrlInNewTab(_consoleUrl);
  }

  /// کپی کردن شماره تماس برای راحتی کاربر.
  void _callSupport(BuildContext context) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    Clipboard.setData(const ClipboardData(text: _supportPhone)).then((_) {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('شماره تماس کپی شد: $_supportPhoneFa'),
          duration: Duration(seconds: 2),
        ),
      );
    });
  }
}
