import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

/// 🔧 تنظیمات Dependency Injection با get_it + injectable.
///
/// این فایل تنها نقطهٔ ورودیِ کانتینر وابستگی‌هاست. پس از مقداردهی
/// Supabase و SharedPreferences در `main.dart` فراخوانی می‌شود.
final GetIt getIt = GetIt.instance;

// ignore: deprecated_member_use
@InjectableInit(preferRelativeImports: true, usesNullSafety: true)
Future<void> configureDependencies() async => getIt.init();
