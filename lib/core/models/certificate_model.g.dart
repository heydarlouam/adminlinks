// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'certificate_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CertificateModel _$CertificateModelFromJson(Map<String, dynamic> json) =>
    CertificateModel(
      id: json['id'] as String? ?? '',
      profilesId: json['profiles_id'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      nameFa: json['name_fa'] as String? ?? '',
      linkUrl: json['link_url'] as String? ?? '',
      isActive: (json['is_active'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$CertificateModelToJson(CertificateModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profilesId,
      'image_url': instance.imageUrl,
      'name_fa': instance.nameFa,
      'link_url': instance.linkUrl,
      'is_active': instance.isActive,
    };
