import 'package:equatable/equatable.dart';

/// رویدادهای بلاک دسته‌بندی‌های منو.
sealed class MenuEvent extends Equatable {
  const MenuEvent();

  @override
  List<Object?> get props => [];
}

/// 📥 بارگذاری دسته‌بندی‌ها به‌همراه تعداد آیتم‌های هر کدام.
final class MenuLoadRequested extends MenuEvent {
  const MenuLoadRequested();
}

/// ➕ افزودن دسته‌بندی جدید.
final class MenuCategoryCreated extends MenuEvent {
  const MenuCategoryCreated({required this.name});

  final String name;

  @override
  List<Object?> get props => [name];
}

/// ✏️ ویرایش دسته‌بندی موجود.
final class MenuCategoryUpdated extends MenuEvent {
  const MenuCategoryUpdated({
    required this.documentId,
    required this.name,
    required this.isActive,
  });

  final String documentId;
  final String name;
  final bool isActive;

  @override
  List<Object?> get props => [documentId, name, isActive];
}

/// 🗑 حذف دسته‌بندی.
final class MenuCategoryDeleted extends MenuEvent {
  const MenuCategoryDeleted({required this.documentId});

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}
