// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    CategoryModel(
      id: json['id'] as String? ?? '',
      profilesId: json['profiles_id'] as String? ?? '',
      nameFa: json['name_fa'] as String? ?? '',
      type: json['type'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profiles_id': instance.profilesId,
      'name_fa': instance.nameFa,
      'type': instance.type,
      'is_active': instance.isActive,
    };
