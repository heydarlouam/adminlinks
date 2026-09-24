import 'package:shamsi_date/shamsi_date.dart';

/// تبدیل رشتهٔ تاریخ ISO به DateTime (در صورت نامعتبری null).
DateTime? parseDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

/// تجزیهٔ امن یک مقدار بولی که ممکن است null، bool واقعی،
/// یا رشته‌های «true»/«false» باشند.
bool parseBool(Object? v) {
  if (v is bool) return v;
  if (v is String) return v.trim().toLowerCase() == 'true';
  if (v is num) return v != 0;
  return false;
}

/// قالب‌بندی تاریخ میلادی به‌صورت کوتاه و خوانا.
String formatDate(DateTime? dt) {
  if (dt == null) return '—';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${dt.year}/${two(dt.month)}/${two(dt.day)} — ${two(dt.hour)}:${two(dt.minute)}';
}

/// قالب شمسی برای نمایش.
String formatJalali(DateTime? dt) {
  if (dt == null) return '—';
  final j = Jalali.fromDateTime(dt);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${j.year}/${two(j.month)}/${two(j.day)} — ${two(j.hour)}:${two(j.minute)}';
}

/// تبدیل رشتهٔ تاریخ شمسی مثل `"1405-12-20"` به [Jalali] (در صورت نامعتبری null).
Jalali? parseJalaliDate(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  try {
    return Jalali(y, m, d);
  } on Exception {
    // تاریخ نامعتبر — مثلاً ۱۴۰۵/۱۲/۳۰ که در تقویم جلالی وجود ندارد
    // (اسفندِ سال غیرکبیسه ۲۹ روزه است).
    return null;
  }
}
