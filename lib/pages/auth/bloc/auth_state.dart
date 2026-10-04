part of 'auth_bloc.dart';

/// 🚦 وضعیت‌های ممکن در بخش احراز هویت.
enum AuthStatus { initial, loading, success, failure }

/// 📦 وضعیت بخش احراز هویت.
final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.message,
    this.rememberMe = false,
    this.isAuthenticated = false,
  });

  /// وضعیت فعلی عملیات (initial/loading/success/failure)
  final AuthStatus status;

  /// پیام موفقیت/خطا برای نمایش در اسنک‌بار
  final String? message;

  /// آیا گزینهٔ «مرا به خاطر بسپار» فعال است؟
  final bool rememberMe;

  /// آیا کاربر با موفقیت وارد شده است؟
  final bool isAuthenticated;

  AuthState copyWith({
    AuthStatus? status,
    String? message,
    bool? rememberMe,
    bool? isAuthenticated,
  }) {
    return AuthState(
      status: status ?? this.status,
      message: message,
      rememberMe: rememberMe ?? this.rememberMe,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }

  @override
  List<Object?> get props => [status, message, rememberMe, isAuthenticated];
}
