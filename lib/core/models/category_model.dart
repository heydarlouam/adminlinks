import 'package:json_annotation/json_annotation.dart';

part 'category_model.g.dart';

/// Profile category model (table `profile_categories`).
///
/// [type] نشان می‌دهد این دسته برای «منو» است یا «نمونه‌کار».
@JsonSerializable(explicitToJson: true, fieldRename: FieldRename.snake)
class CategoryModel {
  const CategoryModel({
    this.id = '',
    this.profilesId = '',
    this.nameFa = '',
    this.type = '',
    this.isActive = true,
  });

  final String id;
  final String profilesId;
  final String nameFa;
  final String type;
  final bool isActive;

  CategoryModel copyWith({
    String? id,
    String? profilesId,
    String? nameFa,
    String? type,
    bool? isActive,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      profilesId: profilesId ?? this.profilesId,
      nameFa: nameFa ?? this.nameFa,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
    );
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id']?.toString() ?? '',
      profilesId: map['profiles_id']?.toString() ?? '',
      nameFa: map['name_fa']?.toString() ?? '',
      type: map['type']?.toString() ?? '',
      isActive: map['is_active'] == true || map['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
  Map<String, dynamic> toMap() => toJson();

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  @override
  String toString() => 'CategoryModel(id: $id, nameFa: $nameFa, type: $type)';
}
