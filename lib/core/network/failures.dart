import 'package:equatable/equatable.dart';

/// ❌ کلاس پایهٔ خطاها در لایهٔ دامین (همان ایدهٔ Failure در dartz).
///
/// ریپازیتوری‌ها به‌جای پرتاب استثنا، `Either<Failure, T>` برمی‌گردانند.
/// این کلاس از `AppException` کاملاً مستقل است: `AppException` در لایهٔ
/// داده رخ می‌دهد و دیتاسورس آن را به `Failure` تبدیل می‌کند.
sealed class Failure extends Equatable {
  const Failure({required this.message, this.code});

  /// پیام فارسیِ آماده برای نمایش به کاربر.
  final String message;

  /// کد خطا (اختیاری).
  final String? code;

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => 'Failure($code): $message';
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure({required super.message, super.code});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({required super.message, super.code});
}

class BadResponseFailure extends Failure {
  const BadResponseFailure({required super.message, super.code});
}

class BadRequestFailure extends Failure {
  const BadRequestFailure({required super.message, super.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({required super.message, super.code});
}

class UnknownFailure extends Failure {
  const UnknownFailure({required super.message, super.code});
}
