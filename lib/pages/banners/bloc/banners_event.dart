import 'package:equatable/equatable.dart';

/// رویدادهای بلاک بنرها.
sealed class BannersEvent extends Equatable {
  const BannersEvent();

  @override
  List<Object?> get props => [];
}

/// 📥 بارگذاری بنرها (همراه با بررسی تنظیمات Arvan).
final class BannersLoadRequested extends BannersEvent {
  const BannersLoadRequested();
}

/// ➕ افزودن بنر جدید.
final class BannerCreated extends BannersEvent {
  const BannerCreated({
    required this.imageUrl,
    required this.linkUrl,
    this.sortOrderInput,
    required this.isActive,
  });

  final String imageUrl;
  final String? linkUrl;
  final String? sortOrderInput;
  final int isActive;

  @override
  List<Object?> get props => [imageUrl, linkUrl, sortOrderInput, isActive];
}

/// ✏️ ویرایش بنر موجود.
final class BannerUpdated extends BannersEvent {
  const BannerUpdated({
    required this.documentId,
    required this.imageUrl,
    required this.linkUrl,
    this.sortOrderInput,
    required this.isActive,
  });

  final String documentId;
  final String imageUrl;
  final String? linkUrl;
  final String? sortOrderInput;
  final int isActive;

  @override
  List<Object?> get props => [
    documentId,
    imageUrl,
    linkUrl,
    sortOrderInput,
    isActive,
  ];
}

/// 🗑 حذف بنر.
final class BannerDeleted extends BannersEvent {
  const BannerDeleted({required this.documentId});

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}

/// 🔀 جابجایی ترتیب نمایش بنرها (drag & drop).
final class BannersReordered extends BannersEvent {
  const BannersReordered({required this.oldIndex, required this.newIndex});

  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [oldIndex, newIndex];
}
