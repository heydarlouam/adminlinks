part of 'card_bloc.dart';

/// وضعیت بلاک کارت‌های بانکی.
final class CardState extends Equatable {
  const CardState({
    this.status = CardStatus.initial,
    this.bankCards = const [],
    this.bankCategories = const [],
    this.message,
  });

  final CardStatus status;
  final List<Map<String, dynamic>> bankCards;
  final List<Map<String, dynamic>> bankCategories;
  final String? message;

  CardState copyWith({
    CardStatus? status,
    List<Map<String, dynamic>>? bankCards,
    List<Map<String, dynamic>>? bankCategories,
    String? message,
  }) {
    return CardState(
      status: status ?? this.status,
      bankCards: bankCards ?? this.bankCards,
      bankCategories: bankCategories ?? this.bankCategories,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, bankCards, bankCategories, message];
}

enum CardStatus { initial, loading, success, failure }
