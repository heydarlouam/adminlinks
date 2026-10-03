// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_catalog_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LinkCatalogModel _$LinkCatalogModelFromJson(Map<String, dynamic> json) =>
    LinkCatalogModel(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      nameFa: json['name_fa'] as String? ?? '',
      iconUrl: json['icon_url'] as String? ?? '',
    );

Map<String, dynamic> _$LinkCatalogModelToJson(LinkCatalogModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'name_fa': instance.nameFa,
      'icon_url': instance.iconUrl,
    };
