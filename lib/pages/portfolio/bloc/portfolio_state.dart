part of 'portfolio_bloc.dart';

/// وضعیت بلاک نمونه‌کار.
final class PortfolioState extends Equatable {
  const PortfolioState({
    this.status = PortfolioStatus.initial,
    this.categories = const [],
    this.itemCounts = const {},
    this.message,
  });

  final PortfolioStatus status;
  final List<Map<String, dynamic>> categories;
  final Map<String, int> itemCounts;
  final String? message;

  PortfolioState copyWith({
    PortfolioStatus? status,
    List<Map<String, dynamic>>? categories,
    Map<String, int>? itemCounts,
    String? message,
  }) {
    return PortfolioState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      itemCounts: itemCounts ?? this.itemCounts,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, categories, itemCounts, message];
}

enum PortfolioStatus { initial, loading, success, failure }
