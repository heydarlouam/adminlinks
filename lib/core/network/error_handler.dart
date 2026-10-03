import 'package:dartz/dartz.dart';

import 'exceptions.dart';
import 'failures.dart';

/// 🔁 تبدیل `AppException` (لایهٔ داده) به `Failure` (لایهٔ دامین).
///
/// دیتاسورس‌ها `AppException` پرتاب می‌کنند و ریپازیتوری‌ها با کمک این
/// تابع آن را به `Failure` تبدیل کرده و داخل `Left` می‌گذارند.
Failure exceptionToFailure(AppException exception) {
  return switch (exception) {
    ServerException() => ServerFailure(
      message: exception.message,
      code: exception.code,
    ),
    AuthException() => AuthFailure(
      message: exception.message,
      code: exception.code,
    ),
    ForbiddenException() => ForbiddenFailure(
      message: exception.message,
      code: exception.code,
    ),
    NotFoundException() => NotFoundFailure(
      message: exception.message,
      code: exception.code,
    ),
    BadResponseException() => BadResponseFailure(
      message: exception.message,
      code: exception.code,
    ),
    BadRequestException() => BadRequestFailure(
      message: exception.message,
      code: exception.code,
    ),
    NetworkException() => NetworkFailure(
      message: exception.message,
      code: exception.code,
    ),
    CacheException() => CacheFailure(
      message: exception.message,
      code: exception.code,
    ),
    TimeoutException() => TimeoutFailure(
      message: exception.message,
      code: exception.code,
    ),
    UnknownException() => UnknownFailure(
      message: exception.message,
      code: exception.code,
    ),
  };
}

/// 🧱 اجرای امنِ یک عملیات دیتاسورس و تبدیل خروجی به `Either`.
///
/// ریپازیتوری‌ها به‌جای try/catch تکراری، عملیات خود را به این تابع
/// می‌سپارند:
///
/// ```dart
/// @override
/// Future<Either<Failure, List<BannerModel>>> getBanners(String profileId) {
///   return guardFuture(() => remoteDataSource.getBanners(profileId));
/// }
/// ```
Future<Either<Failure, T>> guardFuture<T>(Future<T> Function() task) async {
  try {
    return Right(await task());
  } on AppException catch (e) {
    return Left(exceptionToFailure(e));
  } catch (e, stackTrace) {
    // خطایی که پوشش داده نشده بود — برای دیباگ لاگ می‌کنیم.
    print('❌ guardFuture: $e\n$stackTrace');
    return Left(UnknownFailure(message: 'خطای ناشناخته رخ داد'));
  }
}

/// 🧱 اجرای امنِ یک عملیات بدون خروجی (مثل حذف یا به‌روزرسانی).
Future<Either<Failure, Unit>> guardFutureUnit(
  Future<void> Function() task,
) async {
  try {
    await task();
    return const Right(unit);
  } on AppException catch (e) {
    return Left(exceptionToFailure(e));
  } catch (e, stackTrace) {
    print('❌ guardFutureUnit: $e\n$stackTrace');
    return const Right(unit);
  }
}
