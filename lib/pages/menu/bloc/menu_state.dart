import 'package:equatable/equatable.dart';

/// وضعیت بلاک دسته‌بندی‌های منو.
final class MenuState extends Equatable {
  const MenuState({
    this.status = MenuStatus.initial,
    this.categories = const [],
    this.itemCounts = const {},
    this.message,
  });

  /// وضعیت چرخه‌ی حیات صفحه.
  final MenuStatus status;

  /// لیست دسته‌بندی‌ها (به‌صورت Map، همانند کد قدیمی).
  final List<Map<String, dynamic>> categories;

  /// 📊 تعداد آیتم‌های هر دسته (کلید = شناسه‌ی دسته).
  final Map<String, int> itemCounts;

  /// پیام آخرین عملیات (موفقیت یا خطا). رنگ آن بر اساس [status] تعیین می‌شود.
  final String? message;

  MenuState copyWith({
    MenuStatus? status,
    List<Map<String, dynamic>>? categories,
    Map<String, int>? itemCounts,
    String? message,
  }) {
    return MenuState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      itemCounts: itemCounts ?? this.itemCounts,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, categories, itemCounts, message];
}

/// وضعیت‌های ممکن صفحه‌ی منو.
enum MenuStatus {
  /// حالت اولیه.
  initial,

  /// در حال بارگذاری/ذخیره‌سازی.
  loading,

  /// داده‌ها با موفقیت بارگذاری شده‌اند.
  success,

  /// خطایی رخ داده است.
  failure,
}
