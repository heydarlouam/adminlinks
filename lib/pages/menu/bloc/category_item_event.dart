part of 'category_item_bloc.dart';

/// رویدادهای بلاک آیتم‌های دسته‌بندی.
sealed class CategoryItemEvent extends Equatable {
  const CategoryItemEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری آیتم‌های دسته‌بندی.
final class CategoryItemLoadRequested extends CategoryItemEvent {
  const CategoryItemLoadRequested();
}

/// ایجاد آیتم جدید در دسته‌بندی.
final class CategoryItemCreated extends CategoryItemEvent {
  const CategoryItemCreated({
    required this.title,
    this.description,
    this.imageUrl,
    this.price,
    this.clickUrl,
    required this.isActive,
  });

  final String title;
  final String? description;
  final String? imageUrl;
  final String? price;
  final String? clickUrl;
  final bool isActive;

  @override
  List<Object?> get props => [
    title,
    description,
    imageUrl,
    price,
    clickUrl,
    isActive,
  ];
}

/// ویرایش آیتم موجود.
final class CategoryItemUpdated extends CategoryItemEvent {
  const CategoryItemUpdated({
    required this.documentId,
    required this.title,
    this.description,
    this.imageUrl,
    this.price,
    this.clickUrl,
    required this.isActive,
  });

  final String documentId;
  final String title;
  final String? description;
  final String? imageUrl;
  final String? price;
  final String? clickUrl;
  final bool isActive;

  @override
  List<Object?> get props => [
    documentId,
    title,
    description,
    imageUrl,
    price,
    clickUrl,
    isActive,
  ];
}

/// حذف آیتم.
final class CategoryItemDeleted extends CategoryItemEvent {
  const CategoryItemDeleted(this.documentId);

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}
