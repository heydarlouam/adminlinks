part of 'portfolio_bloc.dart';

/// رویدادهای بلاک نمونه‌کار.
sealed class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری دسته‌بندی‌های نمونه‌کار.
final class PortfolioLoadRequested extends PortfolioEvent {
  const PortfolioLoadRequested();
}

/// ایجاد دسته‌بندی نمونه‌کار جدید.
final class PortfolioCategoryCreated extends PortfolioEvent {
  const PortfolioCategoryCreated(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// ویرایش دسته‌بندی نمونه‌کار.
final class PortfolioCategoryUpdated extends PortfolioEvent {
  const PortfolioCategoryUpdated({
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

/// حذف دسته‌بندی نمونه‌کار.
final class PortfolioCategoryDeleted extends PortfolioEvent {
  const PortfolioCategoryDeleted(this.documentId);

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}
