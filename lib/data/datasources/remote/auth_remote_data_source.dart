import 'package:adminlinks/core/models/register_response.dart';
import 'package:adminlinks/core/network/api_config.dart';
import 'package:adminlinks/core/network/exceptions.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 🔐 دیتاسورسِ آنلاینِ احراز هویت.
///
/// قرارداد عملیات مربوط به ورود، خروج و ثبت‌نام کاربر.
abstract class AuthRemoteDataSource {
  /// ورود با ایمیل و رمز عبور.
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  });

  /// خروج از حساب کاربری.
  Future<void> signOut();

  /// ثبت‌نام کاربر جدید از طریق Edge Function `register-user`.
  Future<RegisterResponse> registerUser({
    required String email,
    required String password,
    required String apikeyPanel,
    required String pathUrl,
  });

  /// شناسهٔ کاربرِ فعلی (در صورت ورود).
  String? get currentUserId;
}

/// 🔐 پیاده‌سازیِ دیتاسورسِ آنلاینِ احراز هویت.
@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _client.signInWithEmail(email: email, password: password);
  }

  @override
  Future<void> signOut() => _client.signOut();

  @override
  String? get currentUserId => _client.currentUserId;

  @override
  Future<RegisterResponse> registerUser({
    required String email,
    required String password,
    required String apikeyPanel,
    required String pathUrl,
  }) async {
    final body = await _client.invokeFunction(
      functionName: ApiConfig.functionRegisterUser,
      body: {
        'email': email,
        'password': password,
        'apikey_panel': apikeyPanel,
        'path_url': pathUrl,
      },
    );

    final response = RegisterResponse.fromMap(body);

    if (!response.success) {
      throw ServerException(
        message: response.error.isNotEmpty
            ? response.error
            : response.message.isNotEmpty
            ? response.message
            : 'ثبت‌نام ناموفق بود',
        details: body,
      );
    }

    return response;
  }
}
