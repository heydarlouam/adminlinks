// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_card_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BankCardModel _$BankCardModelFromJson(Map<String, dynamic> json) =>
    BankCardModel(
      id: json['id'] as String? ?? '',
      profilesId: json['profiles_id'] as String? ?? '',
      cardNumber: json['card_number'] as String? ?? '',
      shabaNumber: json['shaba_number'] as String? ?? '',
      iconUrl: json['icon_url'] as String? ?? '',
      nameFa: json['name_fa'] as String? ?? '',
      fullname: json['fullname'] as String? ?? '',
    );

Map<String, dynamic> _$BankCardModelToJson(BankCardModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profilesId,
      'card_number': instance.cardNumber,
      'shaba_number': instance.shabaNumber,
      'icon_url': instance.iconUrl,
      'name_fa': instance.nameFa,
      'fullname': instance.fullname,
    };
