part of 'profile_section_bloc.dart';

/// رویدادهای بلاک بخش پروفایل.
sealed class ProfileSectionEvent extends Equatable {
  const ProfileSectionEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری داده‌های کاربر از حافظهٔ محلی.
final class ProfileSectionLoadRequested extends ProfileSectionEvent {
  const ProfileSectionLoadRequested();
}

/// درخواست همگام‌سازی پروفایل از سرور.
final class ProfileSectionRefreshRequested extends ProfileSectionEvent {
  const ProfileSectionRefreshRequested();
}

/// به‌روزرسانی یک فیلد پروفایل.
final class ProfileSectionFieldUpdated extends ProfileSectionEvent {
  const ProfileSectionFieldUpdated({
    required this.fieldKey,
    required this.newValue,
  });

  final String fieldKey;
  final dynamic newValue;

  @override
  List<Object?> get props => [fieldKey, newValue];
}

/// به‌روزرسانی یا حذف لوگوی پروفایل.
///
/// [logoUrl] خالی یعنی حذف لوگو.
final class ProfileSectionLogoUpdated extends ProfileSectionEvent {
  const ProfileSectionLogoUpdated(this.logoUrl);

  final String logoUrl;

  @override
  List<Object?> get props => [logoUrl];
}

/// خروج از حساب کاربری.
final class ProfileSectionLogoutRequested extends ProfileSectionEvent {
  const ProfileSectionLogoutRequested();
}
