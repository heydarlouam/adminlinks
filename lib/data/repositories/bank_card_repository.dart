import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../core/models/bank_card_model.dart';
import '../../core/network/error_handler.dart';
import '../../core/network/failures.dart';
import '../datasources/remote/bank_card_remote_data_source.dart';

/// 💳 ریپازیتوریِ کارت‌های بانکی.
abstract class BankCardRepository {
  Future<Either<Failure, List<BankCardModel>>> getBankCards(String profileId);

  Future<Either<Failure, BankCardModel>> createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  });

  Future<Either<Failure, Unit>> updateBankCard({
    required String documentId,
    String? cardNumber,
    String? shabaNumber,
    String? fullname,
  });

  Future<Either<Failure, Unit>> deleteBankCard(String documentId);
}

/// 💳 پیاده‌سازیِ ریپازیتوریِ کارت‌های بانکی.
@LazySingleton(as: BankCardRepository)
class BankCardRepositoryImpl implements BankCardRepository {
  BankCardRepositoryImpl(this._remote);

  final BankCardRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<BankCardModel>>> getBankCards(String profileId) {
    return guardFuture(() => _remote.getBankCards(profileId));
  }

  @override
  Future<Either<Failure, BankCardModel>> createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  }) {
    return guardFuture(
      () => _remote.createBankCard(
        profileId: profileId,
        cardNumber: cardNumber,
        shabaNumber: shabaNumber,
        iconUrl: iconUrl,
        nameFa: nameFa,
        fullname: fullname,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> updateBankCard({
    required String documentId,
    String? cardNumber,
    String? shabaNumber,
    String? fullname,
  }) {
    return guardFutureUnit(
      () => _remote.updateBankCard(
        documentId: documentId,
        cardNumber: cardNumber,
        shabaNumber: shabaNumber,
        fullname: fullname,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> deleteBankCard(String documentId) {
    return guardFutureUnit(() => _remote.deleteBankCard(documentId));
  }
}
