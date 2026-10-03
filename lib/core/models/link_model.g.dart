// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LinkModel _$LinkModelFromJson(Map<String, dynamic> json) => LinkModel(
  id: json['id'] as String? ?? '',
  profilesId: json['profiles_id'] as String? ?? '',
  iconUrl: json['icon_url'] as String? ?? '',
  nameFa: json['name_fa'] as String? ?? '',
  linkUrl: json['link_url'] as String? ?? '',
  type: json['type'] as String? ?? '',
  visit: (json['visit'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$LinkModelToJson(LinkModel instance) => <String, dynamic>{
  'id': instance.id,
  'profiles_id': instance.profilesId,
  'icon_url': instance.iconUrl,
  'name_fa': instance.nameFa,
  'link_url': instance.linkUrl,
  'type': instance.type,
  'visit': instance.visit,
};
