import 'package:equatable/equatable.dart';

/// وضعیت بلاک گلوبال پروفایل.
///
/// جایگزین دو ValueNotifier سراسری قدیمی:
/// - `profileRefreshNotifier` (int) → [refreshTick]
/// - `profileSyncingNotifier` (bool) → [isSyncing]
final class ProfileState extends Equatable {
  const ProfileState({this.refreshTick = 0, this.isSyncing = false});

  /// شمارنده‌ی بازسازی منو. هر بار که پروفایل از پنل همگام‌سازی می‌شود
  /// یک واحد افزایش می‌یابد تا MainScreen منو را بر اساس page_type جدید
  /// بازسازی کند.
  final int refreshTick;

  /// 🔒 در حال همگام‌سازی پروفایل. در این حالت:
  /// - باز شدن drawer مسدود می‌شود
  /// - جابجایی بین صفحات مسدود می‌شود
  /// - داشبورد شیمر نشان می‌دهد
  final bool isSyncing;

  ProfileState copyWith({int? refreshTick, bool? isSyncing}) {
    return ProfileState(
      refreshTick: refreshTick ?? this.refreshTick,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props => [refreshTick, isSyncing];
}
