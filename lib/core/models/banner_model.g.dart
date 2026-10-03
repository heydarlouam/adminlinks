// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banner_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BannerModel _$BannerModelFromJson(Map<String, dynamic> json) => BannerModel(
  id: json['id'] as String? ?? '',
  profilesId: json['profiles_id'] as String? ?? '',
  imageUrl: json['image_url'] as String? ?? '',
  linkUrl: json['link_url'] as String? ?? '',
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
  isActive: (json['is_active'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$BannerModelToJson(BannerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profilesId,
      'image_url': instance.imageUrl,
      'link_url': instance.linkUrl,
      'sort_order': instance.sortOrder,
      'is_active': instance.isActive,
    };
