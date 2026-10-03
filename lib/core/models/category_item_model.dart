import 'package:json_annotation/json_annotation.dart';

part 'category_item_model.g.dart';

/// Category item model (table `category_items`).
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class CategoryItemModel {
  const CategoryItemModel({
    this.id = '',
    this.profileCategoriesId = '',
    this.title = '',
    this.description = '',
    this.imageUrl = '',
    this.price = '',
    this.clickUrl = '',
    this.isActive = true,
  });

  final String id;
  final String profileCategoriesId;
  final String title;
  final String description;
  final String imageUrl;
  final String price;
  final String clickUrl;
  final bool isActive;

  CategoryItemModel copyWith({
    String? id,
    String? profileCategoriesId,
    String? title,
    String? description,
    String? imageUrl,
    String? price,
    String? clickUrl,
    bool? isActive,
  }) {
    return CategoryItemModel(
      id: id ?? this.id,
      profileCategoriesId: profileCategoriesId ?? this.profileCategoriesId,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      clickUrl: clickUrl ?? this.clickUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  factory CategoryItemModel.fromMap(Map<String, dynamic> map) {
    return CategoryItemModel(
      id: map['id']?.toString() ?? '',
      profileCategoriesId: map['profile_categories_id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      imageUrl: map['image_url']?.toString() ?? '',
      price: map['price']?.toString() ?? '',
      clickUrl: map['click_url']?.toString() ?? '',
      isActive: map['is_active'] == true || map['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() => _$CategoryItemModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory CategoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryItemModelFromJson(json);

  @override
  String toString() => 'CategoryItemModel(id: $id, title: $title)';
}
