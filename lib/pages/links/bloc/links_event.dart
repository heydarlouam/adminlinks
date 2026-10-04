part of 'links_bloc.dart';

/// رویدادهای بلاک بخش لینک‌ها.
sealed class LinksEvent extends Equatable {
  const LinksEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری لینک‌ها و دسته‌بندی‌ها.
final class LinksLoadRequested extends LinksEvent {
  const LinksLoadRequested();
}

/// ایجاد لینک جدید.
final class LinkCreated extends LinksEvent {
  const LinkCreated({
    required this.profileId,
    required this.iconUrl,
    required this.nameFa,
    required this.linkUrl,
    required this.type,
  });

  final String profileId;
  final String iconUrl;
  final String nameFa;
  final String linkUrl;
  final String type;

  @override
  List<Object?> get props => [profileId, iconUrl, nameFa, linkUrl, type];
}

/// به‌روزرسانی یک لینک.
final class LinkUpdated extends LinksEvent {
  const LinkUpdated({
    required this.documentId,
    required this.nameFa,
    required this.linkUrl,
    required this.iconUrl,
  });

  final String documentId;
  final String nameFa;
  final String linkUrl;
  final String iconUrl;

  @override
  List<Object?> get props => [documentId, nameFa, linkUrl, iconUrl];
}

/// حذف یک لینک.
final class LinkDeleted extends LinksEvent {
  const LinkDeleted(this.documentId);

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}
