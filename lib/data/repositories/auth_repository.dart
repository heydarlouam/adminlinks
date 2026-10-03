import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/network/error_handler.dart';
import '../../core/network/exceptions.dart';
import '../../core/network/failures.dart';
import '../datasources/local/local_storage_data_source.dart';
import '../datasources/remote/auth_remote_data_source.dart';
import '../datasources/remote/user_remote_data_source.dart';

/// 🔐 ریپازیتوریِ احراز هویت.
///
/// مسیرهای مختلف ورود/ثبت‌نام را پوشش می‌دهد و در صورت بروز خطا،
/// `Failure` مناسب را برمی‌گرداند.
abstract class AuthRepository {
  /// ورود با ایمیل و رمز عبور و ذخیرهٔ سشن.
  Future<Either<Failure, Unit>> signInWithEmail({
    required String email,
    required String password,
  });

  /// ثبت‌نام کاربر جدید.
  Future<Either<Failure, Unit>> registerUser({
    required String email,
    required String password,
    required String apikeyPanel,
    required String pathUrl,
  });

  /// خروج از حساب و پاک کردن حافظهٔ محلی.
  Future<Either<Failure, Unit>> signOut();
}

/// 🔐 پیاده‌سازیِ ریپازیتوریِ احراز هویت.
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._authRemote, this._userRemote, this._local);

  final AuthRemoteDataSource _authRemote;
  final UserRemoteDataSource _userRemote;
  final LocalDataSource _local;

  @override
  Future<Either<Failure, Unit>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return guardFutureUnit(() async {
      await _authRemote.signInWithEmail(email: email, password: password);

      // پس از ورود موفق، پروفایل را خوانده و در حافظهٔ محلی ذخیره می‌کنیم.
      final user = await _userRemote.getMyProfile();
      if (user != null) {
        await _local.saveUserSession(user);
      }
    });
  }

  @override
  Future<Either<Failure, Unit>> registerUser({
    required String email,
    required String password,
    required String apikeyPanel,
    required String pathUrl,
  }) async {
    return guardFutureUnit(() async {
      await _authRemote.registerUser(
        email: email,
        password: password,
        apikeyPanel: apikeyPanel,
        pathUrl: pathUrl,
      );
    });
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    return guardFutureUnit(() async {
      await _authRemote.signOut();
      await _local.clearAll();
    });
  }
}
