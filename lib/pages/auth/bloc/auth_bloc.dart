import 'package:adminlinks/data/datasources/local/role_local_storage.dart';
import 'package:adminlinks/data/repositories/auth_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// 🔐 BLoC بخش احراز هویت (ورود و ثبت‌نام).
///
/// عملیات احراز هویت (signIn / register)، ذخیرهٔ تنظیمات «مرا به خاطر
/// بسپار» و ذخیرهٔ نقش کاربر در این BLoC انجام می‌شود. ویجت‌ها فقط
/// رویداد ارسال می‌کنند و بر اساس وضعیت، رابط کاربری را می‌سازند.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthRememberMeToggled>(_onRememberMeToggled);
  }

  final AuthRepository _authRepository = getIt<AuthRepository>();

  /// 🔐 ورود با ایمیل و رمز عبور.
  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (event.email.isEmpty || event.password.isEmpty) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: 'لطفاً ایمیل و رمز عبور را وارد کنید',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AuthStatus.loading, message: null));

    final result = await _authRepository.signInWithEmail(
      email: event.email,
      password: event.password,
    );

    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            message: failure.message.isNotEmpty
                ? failure.message
                : 'ایمیل یا رمز عبور اشتباه است',
          ),
        );
      },
      (_) async {
        // ✅ ذخیرهٔ تنظیمات «مرا به خاطر بسپار»
        final prefs = await SharedPreferences.getInstance();
        if (event.rememberMe) {
          await prefs.setString('saved_email', event.email);
          await prefs.setBool('remember_me', true);
        } else {
          await prefs.remove('saved_email');
          await prefs.setBool('remember_me', false);
        }

        // 🧑‍💼 ذخیرهٔ نقش کاربر (admin / user) از app_metadata
        final role =
            Supabase.instance.client.auth.currentUser?.appMetadata['role']
                ?.toString() ??
            'user';
        await getIt<RoleLocalStorage>().setUserRole(role);

        emit(
          state.copyWith(
            status: AuthStatus.success,
            isAuthenticated: true,
            message: 'ورود با موفقیت انجام شد',
          ),
        );
      },
    );
  }

  /// 📝 ثبت‌نام کاربر جدید.
  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, message: null));

    final result = await _authRepository.registerUser(
      email: event.email,
      password: event.password,
      apikeyPanel: event.apikeyPanel,
      pathUrl: event.pathUrl,
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            message: failure.message.isNotEmpty
                ? failure.message
                : 'خطای ناشناخته',
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            status: AuthStatus.success,
            message: 'ثبت‌نام با موفقیت انجام شد',
          ),
        );
      },
    );
  }

  /// 🔘 تغییر وضعیت «مرا به خاطر بسپار».
  void _onRememberMeToggled(
    AuthRememberMeToggled event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(rememberMe: event.value));
  }
}
