part of 'card_bloc.dart';

/// رویدادهای بلاک کارت‌های بانکی.
sealed class CardEvent extends Equatable {
  const CardEvent();

  @override
  List<Object?> get props => [];
}

/// درخواست بارگذاری کارت‌ها و بانک‌ها.
final class CardsLoadRequested extends CardEvent {
  const CardsLoadRequested();
}

/// ایجاد کارت بانکی جدید.
final class BankCardCreated extends CardEvent {
  const BankCardCreated({
    required this.profileId,
    required this.cardNumber,
    required this.shabaNumber,
    required this.iconUrl,
    required this.nameFa,
    required this.fullname,
  });

  final String profileId;
  final String cardNumber;
  final String shabaNumber;
  final String iconUrl;
  final String nameFa;
  final String fullname;

  @override
  List<Object?> get props => [
    profileId,
    cardNumber,
    shabaNumber,
    iconUrl,
    nameFa,
    fullname,
  ];
}

/// ویرایش کارت بانکی.
final class BankCardUpdated extends CardEvent {
  const BankCardUpdated({
    required this.documentId,
    required this.cardNumber,
    required this.shabaNumber,
    required this.fullname,
  });

  final String documentId;
  final String cardNumber;
  final String shabaNumber;
  final String fullname;

  @override
  List<Object?> get props => [documentId, cardNumber, shabaNumber, fullname];
}

/// حذف کارت بانکی.
final class BankCardDeleted extends CardEvent {
  const BankCardDeleted(this.documentId);

  final String documentId;

  @override
  List<Object?> get props => [documentId];
}
