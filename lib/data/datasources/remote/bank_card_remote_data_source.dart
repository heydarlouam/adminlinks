import 'package:adminlinks/core/models/bank_card_model.dart';
import 'package:adminlinks/core/network/api_client.dart';
import 'package:injectable/injectable.dart';

/// 💳 دیتاسورسِ آنلاینِ کارت‌های بانکی (جدول `bank_cards`).
abstract class BankCardRemoteDataSource {
  Future<List<BankCardModel>> getBankCards(String profileId);

  Future<BankCardModel> createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  });

  Future<void> updateBankCard({
    required String documentId,
    String? cardNumber,
    String? shabaNumber,
    String? fullname,
  });

  Future<void> deleteBankCard(String documentId);
}

/// 💳 پیاده‌سازیِ دیتاسورسِ آنلاینِ کارت‌های بانکی.
@LazySingleton(as: BankCardRemoteDataSource)
class BankCardRemoteDataSourceImpl implements BankCardRemoteDataSource {
  BankCardRemoteDataSourceImpl(this._client);

  final NetworkClient _client;

  @override
  Future<List<BankCardModel>> getBankCards(String profileId) async {
    final rows = await _client.query(
      table: 'bank_cards',
      filter: {'profiles_id': profileId},
    );
    return rows.map(BankCardModel.fromMap).toList();
  }

  @override
  Future<BankCardModel> createBankCard({
    required String profileId,
    required String cardNumber,
    required String shabaNumber,
    required String iconUrl,
    required String nameFa,
    required String fullname,
  }) async {
    final row = await _client.insert(
      table: 'bank_cards',
      values: {
        'profiles_id': profileId,
        'card_number': cardNumber,
        'shaba_number': shabaNumber,
        'icon_url': iconUrl,
        'name_fa': nameFa,
        'fullname': fullname,
      },
    );
    return BankCardModel.fromMap(row);
  }

  @override
  Future<void> updateBankCard({
    required String documentId,
    String? cardNumber,
    String? shabaNumber,
    String? fullname,
  }) async {
    final data = <String, dynamic>{};

    if (cardNumber != null) data['card_number'] = cardNumber;
    if (shabaNumber != null) data['shaba_number'] = shabaNumber;
    if (fullname != null) data['fullname'] = fullname;

    if (data.isEmpty) return;

    await _client.update(
      table: 'bank_cards',
      values: data,
      filter: {'id': documentId},
    );
  }

  @override
  Future<void> deleteBankCard(String documentId) {
    return _client.delete(table: 'bank_cards', filter: {'id': documentId});
  }
}
