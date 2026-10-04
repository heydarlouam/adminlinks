part of 'certificate_bloc.dart';

/// رویدادهای بلاک مجوزها.
sealed class CertificateEvent extends Equatable {
  const CertificateEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری مجوزها.
final class CertificatesLoadRequested extends CertificateEvent {
  const CertificatesLoadRequested();
}

/// ایجاد مجوز جدید.
final class CertificateCreated extends CertificateEvent {
  const CertificateCreated({
    required this.imageUrl,
    required this.nameFa,
    required this.linkUrl,
    required this.isActive,
  });

  final String imageUrl;
  final String nameFa;
  final String? linkUrl;
  final int isActive;

  @override
  List<Object?> get props => [imageUrl, nameFa, linkUrl, isActive];
}

/// ویرایش مجوز.
final class CertificateUpdated extends CertificateEvent {
  const CertificateUpdated({
    required this.documentId,
    required this.imageUrl,
    required this.nameFa,
    required this.linkUrl,
    required this.isActive,
  });

  final String documentId;
  final String imageUrl;
  final String nameFa;
  final String? linkUrl;
  final int isActive;

  @override
  List<Object?> get props => [documentId, imageUrl, nameFa, linkUrl, isActive];
}

/// حذف مجوز.
final class CertificateDeleted extends CertificateEvent {
  const CertificateDeleted(this.documentId);

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}
