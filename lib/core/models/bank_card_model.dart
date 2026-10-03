import 'package:json_annotation/json_annotation.dart';

part 'bank_card_model.g.dart';

/// Bank card model (table `bank_cards`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class BankCardModel {
  const BankCardModel({
    this.id = '',
    this.profilesId = '',
    this.cardNumber = '',
    this.shabaNumber = '',
    this.iconUrl = '',
    this.nameFa = '',
    this.fullname = '',
  });

  final String id;
  final String profilesId;
  final String cardNumber;
  final String shabaNumber;
  final String iconUrl;
  final String nameFa;
  final String fullname;

  BankCardModel copyWith({
    String? id,
    String? profilesId,
    String? cardNumber,
    String? shabaNumber,
    String? iconUrl,
    String? nameFa,
    String? fullname,
  }) {
    return BankCardModel(
      id: id ?? this.id,
      profilesId: profilesId ?? this.profilesId,
      cardNumber: cardNumber ?? this.cardNumber,
      shabaNumber: shabaNumber ?? this.shabaNumber,
      iconUrl: iconUrl ?? this.iconUrl,
      nameFa: nameFa ?? this.nameFa,
      fullname: fullname ?? this.fullname,
    );
  }

  factory BankCardModel.fromMap(Map<String, dynamic> map) {
    return BankCardModel(
      id: map['id']?.toString() ?? '',
      profilesId: map['profiles_id']?.toString() ?? '',
      cardNumber: map['card_number']?.toString() ?? '',
      shabaNumber: map['shaba_number']?.toString() ?? '',
      iconUrl: map['icon_url']?.toString() ?? '',
      nameFa: map['name_fa']?.toString() ?? '',
      fullname: map['fullname']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => _$BankCardModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory BankCardModel.fromJson(Map<String, dynamic> json) =>
      _$BankCardModelFromJson(json);

  @override
  String toString() => 'BankCardModel(id: $id, nameFa: $nameFa)';
}
