part of 'links_bloc.dart';

/// وضعیت بلاک بخش لینک‌ها.
final class LinksState extends Equatable {
  const LinksState({
    this.status = LinksStatus.initial,
    this.links = const [],
    this.categories = const [],
    this.message,
  });

  final LinksStatus status;
  final List<Map<String, dynamic>> links;
  final List<Map<String, dynamic>> categories;
  final String? message;

  LinksState copyWith({
    LinksStatus? status,
    List<Map<String, dynamic>>? links,
    List<Map<String, dynamic>>? categories,
    String? message,
  }) {
    return LinksState(
      status: status ?? this.status,
      links: links ?? this.links,
      categories: categories ?? this.categories,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, links, categories, message];
}

enum LinksStatus { initial, loading, success, failure }
