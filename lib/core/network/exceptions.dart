import 'package:equatable/equatable.dart';

/// 🚨 خطای پایهٔ همهٔ خطاهای لایهٔ شبکه.
///
/// تمام خطاهایی که از دیتاسورس‌ها و ریپازیتوری‌ها بیرون می‌آیند باید
/// به یکی از زیرکلاس‌های این کلاس تبدیل شوند تا UI بتواند بدون توجه
/// به جزئیات فنی (Supabase / http / SharedPreferences) با آن‌ها کار کند.
sealed class AppException extends Equatable {
  const AppException({required this.message, this.code, this.details});

  /// پیام فارسیِ آماده برای نمایش به کاربر.
  final String message;

  /// کد خطا (اختیاری) — مثلاً کد وضعیت HTTP یا کد خطای Supabase.
  final String? code;

  /// جزئیات بیشتر (اختیاری) — برای لاگ‌کردن.
  final dynamic details;

  @override
  List<Object?> get props => [message, code, details];

  @override
  String toString() => 'AppException($code): $message';
}

/// 🌐 خطای سمت سرور (کدهای وضعیت 4xx / 5xx).
class ServerException extends AppException {
  const ServerException({required super.message, super.code, super.details});
}

/// 🔐 خطای احراز هویت (توکن نامعتبر، رمز اشتباه و …).
class AuthException extends AppException {
  const AuthException({required super.message, super.code, super.details});
}

/// 🚫 دسترسی غیرمجاز (RLS یا نقش ناکافی).
class ForbiddenException extends AppException {
  const ForbiddenException({required super.message, super.code, super.details});
}

/// 🔍 منبع مورد نظر پیدا نشد.
class NotFoundException extends AppException {
  const NotFoundException({required super.message, super.code, super.details});
}

/// 📦 بدنهٔ پاسخ سرور نامعتبر است (JSON خراب یا ساختار غیرمنتظره).
class BadResponseException extends AppException {
  const BadResponseException({
    required super.message,
    super.code,
    super.details,
  });
}

/// ❌ درخواست از سمت کلاینت نامعتبر است (فیلد خالی، فرمت اشتباه و …).
class BadRequestException extends AppException {
  const BadRequestException({
    required super.message,
    super.code,
    super.details,
  });
}

/// 📡 خطای ارتباط با شبکه (قطعی اینترنت، تایم‌اوت، DNS و …).
class NetworkException extends AppException {
  const NetworkException({required super.message, super.code, super.details});
}

/// 💾 خطای لایهٔ آفلاین (SharedPreferences).
class CacheException extends AppException {
  const CacheException({required super.message, super.code, super.details});
}

/// ⏳ عملیات طولانی شد و تایم‌اوت خورد.
class TimeoutException extends AppException {
  const TimeoutException({required super.message, super.code, super.details});
}

/// 🧩 خطای ناشناختهٔ پوشش‌داده‌نشده.
class UnknownException extends AppException {
  const UnknownException({required super.message, super.code, super.details});
}
