import 'package:equatable/equatable.dart';

/// رویدادهای بلاک گلوبال پروفایل.
///
/// این بلاک جایگزین دو ValueNotifier سراسری قدیمی شده است:
/// `profileRefreshNotifier` و `profileSyncingNotifier`.
sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// 🔄 پروفایل از پنل همگام‌سازی شد — منو باید بر اساس page_type بازسازی شود.
///
/// معادل قدیمی: `profileRefreshNotifier.value++`
final class ProfileRefreshed extends ProfileEvent {
  const ProfileRefreshed();
}

/// 🔒 شروع/پایان همگام‌سازی پروفایل — منو قفل و داشبورد شیمر می‌شود.
///
/// معادل قدیمی: `profileSyncingNotifier.value = true/false`
final class ProfileSyncingChanged extends ProfileEvent {
  const ProfileSyncingChanged({required this.isSyncing});

  final bool isSyncing;

  @override
  List<Object?> get props => [isSyncing];
}
