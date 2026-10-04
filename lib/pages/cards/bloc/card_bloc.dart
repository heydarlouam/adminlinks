import 'package:adminlinks/data/datasources/local/user_local_storage.dart';
import 'package:adminlinks/data/repositories/bank_card_repository.dart';
import 'package:adminlinks/data/repositories/category_repository.dart';
import 'package:adminlinks/injection.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'card_event.dart';
part 'card_state.dart';

/// بلاک مدیریت کارت‌های بانکی.
class CardBloc extends Bloc<CardEvent, CardState> {
  CardBloc() : super(const CardState()) {
    on<CardsLoadRequested>(_onLoadRequested);
    on<BankCardCreated>(_onCardCreated);
    on<BankCardUpdated>(_onCardUpdated);
    on<BankCardDeleted>(_onCardDeleted);
  }

  final _cardRepository = getIt<BankCardRepository>();
  final _categoryRepository = getIt<CategoryRepository>();
  final _userLocalStorage = getIt<UserLocalStorage>();

  Future<void> _onLoadRequested(
    CardsLoadRequested event,
    Emitter<CardState> emit,
  ) async {
    emit(state.copyWith(status: CardStatus.loading));
    try {
      final cards = await _cardRepository.getBankCards(
        _userLocalStorage.userId,
      );
      final bankCats = await _categoryRepository.getCategoriesByType('card');

      cards.fold(
        (failure) => emit(
          state.copyWith(
            status: CardStatus.failure,
            message: failure.message,
          ),
        ),
        (cards) {
          bankCats.fold(
            (failure) => emit(
              state.copyWith(
                status: CardStatus.failure,
                message: failure.message,
              ),
            ),
            (bankCats) {
              emit(
                state.copyWith(
                  status: CardStatus.success,
                  bankCards: cards.map((c) => c.toMap()).toList(),
                  bankCategories: bankCats.map((c) => c.toMap()).toList(),
                  message: null,
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CardStatus.failure,
          message: 'خطا در بارگذاری: $e',
        ),
      );
    }
  }

  Future<void> _onCardCreated(
    BankCardCreated event,
    Emitter<CardState> emit,
  ) async {
    emit(state.copyWith(status: CardStatus.loading));
    final result = await _cardRepository.createBankCard(
      profileId: event.profileId,
      cardNumber: event.cardNumber,
      shabaNumber: event.shabaNumber,
      iconUrl: event.iconUrl,
      nameFa: event.nameFa,
      fullname: event.fullname,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CardStatus.failure,
          message: failure.message,
        ),
      ),
      (card) => emit(
        state.copyWith(
          status: CardStatus.success,
          bankCards: [...state.bankCards, card.toMap()],
          message: 'کارت با موفقیت اضافه شد',
        ),
      ),
    );
  }

  Future<void> _onCardUpdated(
    BankCardUpdated event,
    Emitter<CardState> emit,
  ) async {
    emit(state.copyWith(status: CardStatus.loading));
    final result = await _cardRepository.updateBankCard(
      documentId: event.documentId,
      cardNumber: event.cardNumber,
      shabaNumber: event.shabaNumber,
      fullname: event.fullname,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CardStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final cards = List<Map<String, dynamic>>.from(state.bankCards);
        final index = cards.indexWhere((c) => c['id'] == event.documentId);
        if (index != -1) {
          cards[index]['card_number'] = event.cardNumber;
          cards[index]['shaba_number'] = event.shabaNumber;
          cards[index]['fullname'] = event.fullname;
        }
        emit(
          state.copyWith(
            status: CardStatus.success,
            bankCards: cards,
            message: 'کارت با موفقیت ویرایش شد',
          ),
        );
      },
    );
  }

  Future<void> _onCardDeleted(
    BankCardDeleted event,
    Emitter<CardState> emit,
  ) async {
    emit(state.copyWith(status: CardStatus.loading));
    final result = await _cardRepository.deleteBankCard(event.documentId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CardStatus.failure,
          message: failure.message,
        ),
      ),
      (_) {
        final cards = List<Map<String, dynamic>>.from(state.bankCards);
        cards.removeWhere((c) => c['id'] == event.documentId);
        emit(
          state.copyWith(
            status: CardStatus.success,
            bankCards: cards,
            message: 'کارت با موفقیت حذف شد',
          ),
        );
      },
    );
  }
}
