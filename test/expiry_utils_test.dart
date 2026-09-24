import 'package:flutter_test/flutter_test.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// نسخهٔ تستیِ محاسبه که در lib/utils/expiry_utils.dart قرار دارد.
/// (در تست‌ها مستقیماً از همان تابع استفاده می‌کنیم.)
import 'package:adminlinks/utils/expiry_utils.dart';

void main() {
  group('computeExpiry - تفاضل روزهای تقویمی', () {
    final now = Jalali.now();

    test('انقضای امروز → ۰ روز باقی‌مانده', () {
      final expiry =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final res = computeExpiry(expireDate: expiry, createdAt: null);
      expect(res, isNotNull);
      expect(res!.daysLeft, 0);
      expect(res.expired, isFalse);
    });

    test('انقضای فردا → ۱ روز باقی‌مانده', () {
      final tomorrow = now + 1;
      final expiry =
          '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
      final res = computeExpiry(expireDate: expiry, createdAt: null);
      expect(res!.daysLeft, 1);
      expect(res.expired, isFalse);
    });

    test('انقضای ۳ روز بعد → ۲ روز باقی‌مانده', () {
      final d = now + 2;
      final expiry =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final res = computeExpiry(expireDate: expiry, createdAt: null);
      expect(res!.daysLeft, 2);
    });

    test('دیروز → منقضی شده (daysLeft منفی)', () {
      final yesterday = now - 1;
      final expiry =
          '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
      final res = computeExpiry(expireDate: expiry, createdAt: null);
      expect(res!.daysLeft, -1);
      expect(res.expired, isTrue);
    });

    test('رشتهٔ خالی → null', () {
      expect(computeExpiry(expireDate: '', createdAt: null), isNull);
      expect(computeExpiry(expireDate: null, createdAt: null), isNull);
    });

    test('تاریخ نامعتبر → null', () {
      // ماه ۱۳ در تقویم جلالی وجود ندارد
      expect(computeExpiry(expireDate: '1403-13-01', createdAt: null), isNull);
      // روز ۳۲ وجود ندارد
      expect(computeExpiry(expireDate: '1403-01-32', createdAt: null), isNull);
      // فرمت نادرست
      expect(computeExpiry(expireDate: '1403/01/15', createdAt: null), isNull);
      expect(computeExpiry(expireDate: 'نامعتبر', createdAt: null), isNull);
    });

    test('پیشرفت بین ۰ و ۱ و درست در میانهٔ دوره', () {
      // ساخت ۱۰ روز پیش، انقضا ۱۰ روز بعد → باید حدود ۰.۵ باشد.
      final created = DateTime.now().subtract(const Duration(days: 10));
      final d = now + 10;
      final expiry =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final res = computeExpiry(expireDate: expiry, createdAt: created);
      expect(res!.daysLeft, 10);
      expect(res.progress, greaterThan(0.4));
      expect(res.progress, lessThan(0.6));
    });

    test('پیشرفت clamp می‌شود (انقضای گذشته)', () {
      final created = DateTime.now().subtract(const Duration(days: 100));
      final d = now - 5;
      final expiry =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final res = computeExpiry(expireDate: expiry, createdAt: created);
      expect(res!.progress, 1.0);
    });
  });
}
