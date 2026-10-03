import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:adminlinks/admin/global/expired_account_guard.dart';
import 'package:adminlinks/data/datasources/local/expiry_local_storage.dart';
import 'package:adminlinks/data/datasources/local/prefs_holder.dart';
import 'package:adminlinks/injection.dart';

/// 🚫 تست‌های گاردِ حسابِ منقضی.
///
/// دیتاسورس‌های محلی از `SharedPreferences` استفاده می‌کنند، پس در تست‌ها
/// باید `SharedPreferences.setMockInitialValues()` را صدا بزنیم و سپس
/// `PrefsHolder` و get_it را مقداردهی کنیم.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefsHolder.init();
    getIt.reset();
    await configureDependencies();
  });

  /// تنظیم مستقیمِ تاریخ انقضا در حافظهٔ موقت.
  Future<void> setExpireDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LocalStorageKeys.userExpireDate, date);
  }

  group('ExpiredAccountGuard', () {
    test('حساب بدون تاریخ انقضا → منقضی نیست', () {
      expect(getIt<ExpiryLocalStorage>().isExpired, isFalse);
      expect(ExpiredAccountGuard.isExpired, isFalse);
    });

    test('حساب با انقضای گذشته → منقضی است و daysOverdue مثبت است', () async {
      await setExpireDate('1400-01-01');
      expect(getIt<ExpiryLocalStorage>().isExpired, isTrue);
      expect(ExpiredAccountGuard.isExpired, isTrue);
      expect(ExpiredAccountGuard.daysOverdue, greaterThan(0));
    });

    test('حساب با انقضای آینده → منقضی نیست', () async {
      await setExpireDate('1500-01-01');
      expect(getIt<ExpiryLocalStorage>().isExpired, isFalse);
      expect(ExpiredAccountGuard.isExpired, isFalse);
      expect(ExpiredAccountGuard.daysOverdue, equals(0));
    });

    testWidgets(
      'blockIfExpired وقتی منقضی نیست false برمی‌گرداند و دیالوگ نمی‌آورد',
      (tester) async {
        await setExpireDate('1500-01-01');

        final messengerKey = GlobalKey<ScaffoldMessengerState>();
        await tester.pumpWidget(
          MaterialApp(
            home: ScaffoldMessenger(
              key: messengerKey,
              child: const Scaffold(body: SizedBox.shrink()),
            ),
          ),
        );
        final context = messengerKey.currentContext!;

        final result = ExpiredAccountGuard.blockIfExpired(context);
        expect(result, isFalse);

        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
      },
    );

    testWidgets(
      'blockIfExpired وقتی منقضی است true برمی‌گرداند و دیالوگ می‌آورد',
      (tester) async {
        await setExpireDate('1400-01-01');

        final messengerKey = GlobalKey<ScaffoldMessengerState>();
        await tester.pumpWidget(
          MaterialApp(
            home: ScaffoldMessenger(
              key: messengerKey,
              child: const Scaffold(body: SizedBox.shrink()),
            ),
          ),
        );
        final context = messengerKey.currentContext!;

        final result = ExpiredAccountGuard.blockIfExpired(context);
        expect(result, isTrue);

        // دیالوگ باید نمایش داده شده باشد
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text('اعتبار حساب به پایان رسیده است'), findsOneWidget);
        expect(find.text('ورود به کنسول tmlinks'), findsOneWidget);
      },
    );

    testWidgets('دیالوگ شمارهٔ تماس و دکمهٔ بستن را دارد', (tester) async {
      await setExpireDate('1400-01-01');

      final messengerKey = GlobalKey<ScaffoldMessengerState>();
      await tester.pumpWidget(
        MaterialApp(
          home: ScaffoldMessenger(
            key: messengerKey,
            child: const Scaffold(body: SizedBox.shrink()),
          ),
        ),
      );
      final context = messengerKey.currentContext!;

      ExpiredAccountGuard.showExpiredAccountDialog(context);
      await tester.pumpAndSettle();

      expect(find.textContaining('تماس جهت فعال‌سازی'), findsOneWidget);
      expect(find.text('بستن'), findsOneWidget);
    });
  });
}
