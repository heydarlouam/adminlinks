// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String? ?? '',
  userId: json['user_id'] as String? ?? '',
  fullname: json['fullname'] as String? ?? '',
  brandName: json['brand_name'] as String? ?? '',
  bio: json['bio'] as String? ?? '',
  pathUrl: json['path_url'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
  logoUrl: json['logo_url'] as String? ?? '',
  domainUrl: json['domain_url'] as String? ?? '',
  expireDate: json['expire_date'] as String? ?? '',
  visit: (json['visit'] as num?)?.toInt() ?? 0,
  changeLogoColor: json['change_logo_color'] as bool? ?? false,
  saveContact: json['save_contact'] as bool? ?? false,
  viewPhoneNumber: json['view_phone_number'] as bool? ?? false,
  pageType:
      (json['page_type'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  fonts: json['fonts'] as String? ?? 'vazir',
  createdAt: json['created_at'] as String? ?? '',
  apikeyPanel: json['apikey_panel'] as String? ?? '',
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'fullname': instance.fullname,
  'brand_name': instance.brandName,
  'bio': instance.bio,
  'path_url': instance.pathUrl,
  'phone': instance.phone,
  'logo_url': instance.logoUrl,
  'domain_url': instance.domainUrl,
  'expire_date': instance.expireDate,
  'visit': instance.visit,
  'change_logo_color': instance.changeLogoColor,
  'save_contact': instance.saveContact,
  'view_phone_number': instance.viewPhoneNumber,
  'page_type': instance.pageType,
  'fonts': instance.fonts,
  'created_at': instance.createdAt,
  'apikey_panel': instance.apikeyPanel,
};
