// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CategoryItemModel _$CategoryItemModelFromJson(Map<String, dynamic> json) =>
    CategoryItemModel(
      id: json['id'] as String? ?? '',
      profileCategoriesId: json['profile_categories_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      price: json['price'] as String? ?? '',
      clickUrl: json['click_url'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );

Map<String, dynamic> _$CategoryItemModelToJson(CategoryItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profile_categories_id': instance.profileCategoriesId,
      'title': instance.title,
      'description': instance.description,
      'image_url': instance.imageUrl,
      'price': instance.price,
      'click_url': instance.clickUrl,
      'is_active': instance.isActive,
    };
