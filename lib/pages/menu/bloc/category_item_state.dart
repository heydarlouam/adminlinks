part of 'category_item_bloc.dart';

/// وضعیت بلاک آیتم‌های دسته‌بندی.
final class CategoryItemState extends Equatable {
  const CategoryItemState({
    this.status = CategoryItemStatus.initial,
    this.items = const [],
    this.message,
  });

  /// وضعیت چرخه‌ی حیات صفحه.
  final CategoryItemStatus status;

  /// لیست آیتم‌های دسته‌بندی (به‌صورت Map، همانند کد قدیمی).
  final List<Map<String, dynamic>> items;

  /// پیام آخرین عملیات (موفقیت یا خطا).
  final String? message;

  CategoryItemState copyWith({
    CategoryItemStatus? status,
    List<Map<String, dynamic>>? items,
    String? message,
  }) {
    return CategoryItemState(
      status: status ?? this.status,
      items: items ?? this.items,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, items, message];
}

/// وضعیت‌های ممکن صفحه‌ی آیتم‌های دسته‌بندی.
enum CategoryItemStatus {
  /// حالت اولیه.
  initial,

  /// در حال بارگذاری/ذخیره‌سازی.
  loading,

  /// داده‌ها با موفقیت بارگذاری شده‌اند.
  success,

  /// خطایی رخ داده است.
  failure,
}
