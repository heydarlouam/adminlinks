// تولیدشده توسط فیکارو — دستی ویرایش نکنید.
import '../http.dart';

/// bank_cards
class BankCards {
  BankCards({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.cardNumber,
    this.shabaNumber,
    this.iconUrl,
    this.nameFa,
    this.fullname,
    this.profilesId,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  /// card_number
  final String? cardNumber;
  /// shaba_number
  final String? shabaNumber;
  /// icon_url
  final String? iconUrl;
  /// name_fa
  final String? nameFa;
  /// fullname
  final String? fullname;
  /// شناسهٔ profiles
  final String? profilesId;

  factory BankCards.fromJson(Map<String, dynamic> j) => BankCards(
        id: j['id'] as String,
        createdAt: parseDate(j['createdAt'])!,
        updatedAt: parseDate(j['updatedAt'])!,
        cardNumber: j['card_number'] as String?,
        shabaNumber: j['shaba_number'] as String?,
        iconUrl: j['icon_url'] as String?,
        nameFa: j['name_fa'] as String?,
        fullname: j['fullname'] as String?,
        profilesId: j['profiles_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': formatDate(createdAt),
        'updatedAt': formatDate(updatedAt),
        'card_number': cardNumber,
        'shaba_number': shabaNumber,
        'icon_url': iconUrl,
        'name_fa': nameFa,
        'fullname': fullname,
        'profiles_id': profilesId,
      };
}

/// ورودی ساخت یا ویرایش `bank_cards`. هر فیلدی که مقدار ندهید فرستاده نمی‌شود،
/// پس همین کلاس برای ویرایش جزئی هم درست است.
class BankCardsInput {
  BankCardsInput({
    this.cardNumber,
    this.shabaNumber,
    this.iconUrl,
    this.nameFa,
    this.fullname,
    this.profilesId,
  });

  /// card_number
  final String? cardNumber;
  /// shaba_number
  final String? shabaNumber;
  /// icon_url
  final String? iconUrl;
  /// name_fa
  final String? nameFa;
  /// fullname
  final String? fullname;
  /// شناسهٔ profiles
  final String? profilesId;

  Map<String, dynamic> toJson() => {
        if (cardNumber != null) 'card_number': cardNumber,
        if (shabaNumber != null) 'shaba_number': shabaNumber,
        if (iconUrl != null) 'icon_url': iconUrl,
        if (nameFa != null) 'name_fa': nameFa,
        if (fullname != null) 'fullname': fullname,
        if (profilesId != null) 'profiles_id': profilesId,
      };
}
