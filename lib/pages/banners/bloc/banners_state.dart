import 'package:equatable/equatable.dart';

/// وضعیت بلاک بنرها.
final class BannersState extends Equatable {
  const BannersState({
    this.status = BannersStatus.initial,
    this.banners = const [],
    this.hasArvanConfig = false,
    this.message,
  });

  /// وضعیت چرخه‌ی حیات صفحه.
  final BannersStatus status;

  /// لیست بنرها (به‌صورت Map، همانند کد قدیمی).
  final List<Map<String, dynamic>> banners;

  /// آیا تنظیمات Arvan Cloud برای آپلود تصویر وجود دارد؟
  final bool hasArvanConfig;

  /// پیام آخرین عملیات (موفقیت یا خطا). رنگ آن بر اساس [status] تعیین می‌شود.
  final String? message;

  BannersState copyWith({
    BannersStatus? status,
    List<Map<String, dynamic>>? banners,
    bool? hasArvanConfig,
    String? message,
  }) {
    return BannersState(
      status: status ?? this.status,
      banners: banners ?? this.banners,
      hasArvanConfig: hasArvanConfig ?? this.hasArvanConfig,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, banners, hasArvanConfig, message];
}

/// وضعیت‌های ممکن صفحه‌ی بنرها.
enum BannersStatus {
  /// حالت اولیه.
  initial,

  /// در حال بارگذاری/ذخیره‌سازی.
  loading,

  /// داده‌ها با موفقیت بارگذاری شده‌اند.
  success,

  /// خطایی رخ داده است.
  failure,
}
