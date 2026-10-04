part of 'auth_bloc.dart';

/// 🔐 رویدادهای بخش احراز هویت.
sealed class AuthEvent extends Equatable {
  const AuthEvent();
}

/// 📨 درخواست ورود با ایمیل و رمز عبور.
final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.email,
    required this.password,
    required this.rememberMe,
  });

  final String email;
  final String password;
  final bool rememberMe;

  @override
  List<Object?> get props => [email, password, rememberMe];
}

/// 📝 درخواست ثبت‌نام کاربر جدید.
final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.email,
    required this.password,
    required this.apikeyPanel,
    required this.pathUrl,
  });

  final String email;
  final String password;
  final String apikeyPanel;
  final String pathUrl;

  @override
  List<Object?> get props => [email, password, apikeyPanel, pathUrl];
}

/// 🔘 تغییر وضعیت «مرا به خاطر بسپار».
final class AuthRememberMeToggled extends AuthEvent {
  const AuthRememberMeToggled(this.value);

  final bool value;

  @override
  List<Object?> get props => [value];
}
